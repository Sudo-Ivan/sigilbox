import type { Pipe } from '../crypto/handshake';
import { maxFrameBytes } from '../crypto/handshake';

// Minimal WebSocket surface shared by the browser WebSocket and the ws
// package in Node. One binary message is one frame body.
export interface WebSocketLike {
  binaryType: string;
  readyState: number;
  send(data: Uint8Array): void;
  close(): void;
  addEventListener(type: string, listener: (event: never) => void): void;
}

export function pipeFromWebSocket(socket: WebSocketLike): Pipe {
  const queue: Uint8Array[] = [];
  const waiters: ((value: Uint8Array | null) => void)[] = [];
  let closed = false;
  const push = (value: Uint8Array | null) => {
    const waiter = waiters.shift();
    if (waiter) waiter(value);
    else if (value !== null) queue.push(value);
  };
  socket.addEventListener('message', ((event: { data: unknown }) => {
    if (closed) return;
    const data = event.data;
    let bytes: Uint8Array | null = null;
    if (data instanceof ArrayBuffer) bytes = new Uint8Array(data);
    else if (ArrayBuffer.isView(data)) bytes = new Uint8Array(data.buffer, data.byteOffset, data.byteLength);
    else if (data instanceof Uint8Array) bytes = data;
    const proc = (globalThis as { process?: { env?: Record<string,string>, stderr?: { write(s:string): void } } }).process;
    if (proc?.env?.WS_DEBUG) proc.stderr?.write(`in ${bytes?.length ?? 0}\n`);
    if (!bytes || bytes.length > maxFrameBytes + 4) {
      socket.close();
      return;
    }
    push(new Uint8Array(bytes));
  }) as never);
  const finish = () => {
    if (closed) return;
    closed = true;
    while (waiters.length > 0) waiters.shift()!(null);
  };
  socket.addEventListener('close', finish as never);
  socket.addEventListener('error', finish as never);
  return {
    send(body: Uint8Array) {
      const proc2 = (globalThis as { process?: { env?: Record<string,string>, stderr?: { write(s:string): void } } }).process;
      if (proc2?.env?.WS_DEBUG) proc2.stderr?.write(`out ${body.length}\n`);
      if (!closed) socket.send(body);
    },
    recv(): Promise<Uint8Array | null> {
      if (queue.length > 0) return Promise.resolve(queue.shift()!);
      if (closed) return Promise.resolve(null);
      return new Promise((resolve) => waiters.push(resolve));
    },
    close() {
      finish();
      try {
        socket.close();
      } catch {
        // already closed
      }
    },
  };
}
