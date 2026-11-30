// Sigilbox bridge relay. Blind pipe: it sees ciphertext, sizes, timing and
// room ids, never plaintext. Rooms live at /r/<32 hex>. The first socket
// waits, the second pipes both ways, a third is rejected. No payload logging.
import { createServer } from 'node:http';
import type { IncomingMessage } from 'node:http';
import { WebSocketServer, WebSocket } from 'ws';

const PORT = parseInt(process.env.PORT ?? '8788', 10);
const HOST = process.env.HOST ?? '0.0.0.0';
const MAX_MESSAGE = 64 * 1024;
const IDLE_MS = parseInt(process.env.IDLE_MS ?? '90000', 10);
const MAX_ROOMS = parseInt(process.env.MAX_ROOMS ?? '10000', 10);
const MAX_PER_IP = parseInt(process.env.MAX_PER_IP ?? '20', 10);
const CONNECTS_PER_MIN = parseInt(process.env.CONNECTS_PER_MIN ?? '60', 10);
const TRUST_PROXY = process.env.TRUST_PROXY === '1';
const LOG_IPS = process.env.LOG_IPS === '1';

interface Room {
  a: WebSocket | null;
  b: WebSocket | null;
  timer: ReturnType<typeof setTimeout> | null;
}

const rooms = new Map<string, Room>();
const perIp = new Map<string, number>();
const connects = new Map<string, number[]>();
let totalConnections = 0;

function clientIp(req: IncomingMessage): string {
  if (TRUST_PROXY) {
    const fwd = req.headers['x-forwarded-for'];
    if (typeof fwd === 'string' && fwd.length > 0) return fwd.split(',')[0]!.trim();
  }
  return req.socket.remoteAddress ?? 'unknown';
}

function rateLimited(ip: string): boolean {
  const now = Date.now();
  const list = (connects.get(ip) ?? []).filter((t) => now - t < 60000);
  list.push(now);
  connects.set(ip, list);
  return list.length > CONNECTS_PER_MIN;
}

function logCounts(line: string, ip?: string) {
  const who = LOG_IPS && ip ? ` ip=${ip}` : '';
  console.log(`${new Date().toISOString()} ${line}${who}`);
}

function closeRoom(id: string, room: Room) {
  if (room.timer) clearTimeout(room.timer);
  for (const socket of [room.a, room.b]) {
    if (socket && socket.readyState === WebSocket.OPEN) socket.close(1000, 'room closed');
  }
  rooms.delete(id);
}

export const server = createServer((req, res) => {
  if (req.url === '/healthz') {
    res.writeHead(200, { 'content-type': 'application/json' });
    res.end(JSON.stringify({ ok: true, rooms: rooms.size, connections: totalConnections }));
    return;
  }
  res.writeHead(404);
  res.end();
});

const wss = new WebSocketServer({ noServer: true });

server.on('upgrade', (req, socket, head) => {
  const match = /^\/r\/([0-9a-f]{32})$/.exec(req.url ?? '');
  const ip = clientIp(req);
  if (!match) {
    socket.write('HTTP/1.1 404 Not Found\r\n\r\n');
    socket.destroy();
    return;
  }
  if (rateLimited(ip)) {
    socket.write('HTTP/1.1 429 Too Many Requests\r\n\r\n');
    socket.destroy();
    return;
  }
  const roomId = match[1]!;
  let room = rooms.get(roomId);
  if (!room && rooms.size >= MAX_ROOMS) {
    socket.write('HTTP/1.1 503 Service Unavailable\r\n\r\n');
    socket.destroy();
    return;
  }
  if ((perIp.get(ip) ?? 0) >= MAX_PER_IP) {
    socket.write('HTTP/1.1 429 Too Many Requests\r\n\r\n');
    socket.destroy();
    return;
  }
  if (room && room.a && room.b) {
    socket.write('HTTP/1.1 409 Conflict\r\n\r\n');
    socket.destroy();
    return;
  }
  wss.handleUpgrade(req, socket, head, (ws) => {
    totalConnections++;
    perIp.set(ip, (perIp.get(ip) ?? 0) + 1);
    if (!room) {
      room = { a: null, b: null, timer: null };
      rooms.set(roomId, room);
    }
    const side = room.a === null ? 'a' : 'b';
    room[side] = ws;
    logCounts(`connect room=${roomId.slice(0, 8)} side=${side} rooms=${rooms.size}`, ip);
    const armIdle = () => {
      if (room!.timer) clearTimeout(room!.timer);
      room!.timer = setTimeout(() => closeRoom(roomId, room!), IDLE_MS);
    };
    armIdle();
    ws.on('message', (data: Buffer, isBinary: boolean) => {
      if (data.length > MAX_MESSAGE) {
        ws.close(1009, 'too large');
        return;
      }
      armIdle();
      const other = side === 'a' ? room!.b : room!.a;
      if (other && other.readyState === WebSocket.OPEN) {
        other.send(data, { binary: isBinary });
      }
    });
    let left = false;
    const leave = () => {
      if (left) return;
      left = true;
      const count = Math.max(0, (perIp.get(ip) ?? 1) - 1);
      if (count === 0) perIp.delete(ip);
      else perIp.set(ip, count);
      if (!rooms.has(roomId)) return;
      room![side] = null;
      // When either side leaves, the room closes: a half-open pipe is never
      // useful because the handshake cannot resume mid-stream.
      closeRoom(roomId, room!);
      logCounts(`close room=${roomId.slice(0, 8)} rooms=${rooms.size}`, ip);
    };
    ws.on('close', leave);
    ws.on('error', leave);
  });
});

if (process.env.RELAY_TEST !== '1') {
  server.listen(PORT, HOST, () => {
    console.log(`sigilbox relay listening on ${HOST}:${PORT}`);
  });
  for (const signal of ['SIGINT', 'SIGTERM'] as const) {
    process.on(signal, () => {
      console.log('shutting down');
      for (const [id, room] of rooms) closeRoom(id, room);
      server.close(() => process.exit(0));
      setTimeout(() => process.exit(0), 3000);
    });
  }
}
