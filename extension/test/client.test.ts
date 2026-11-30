import { describe, it, expect } from 'vitest';
import { createServer } from 'node:http';
import { WebSocketServer, WebSocket } from 'ws';
import type { AddressInfo } from 'node:net';
import { pipeFromWebSocket } from '../src/protocol/ws_pipe';
import { BridgeClient } from '../src/protocol/client';
import { handshake } from '../src/crypto/handshake';
import { encodeMessage, parseMessage } from '../src/protocol/messages';
import { randomBytes } from '../src/crypto/primitives';

// Full pairing + find + code against a scripted peer that speaks the real
// protocol from the same vectors logic.
describe('bridge client against scripted peer', () => {
  it('pairs, finds and gets a code', async () => {
    const serverId = randomBytes(32);
    const psk = randomBytes(32);
    const http = createServer();
    const wss = new WebSocketServer({ server: http });
    wss.on('connection', async (ws: WebSocket) => {
      const pipe = pipeFromWebSocket(ws as never);
      const channel = await handshake({
        pipe,
        initiator: false,
        identityPriv: serverId,
        psk,
      }).catch(() => null);
      if (!channel) return ws.close();
      for (;;) {
        const frame = await channel.recv();
        if (frame === null) return;
        const message = parseMessage(frame);
        if (!message) continue;
        if (message.t === 'hello') {
          channel.send(encodeMessage({ t: 'hello', ver: 1, state: 'unlocked', comfort: 'ask' }));
        } else if (message.t === 'find') {
          channel.send(encodeMessage({ t: 'candidates', items: [{ id: 'x1', issuer: 'GitHub', name: 'ivan', linked: true }] }));
        } else if (message.t === 'code') {
          channel.send(encodeMessage({ t: 'code', code: '424242', validFor: 12 }));
        } else if (message.t === 'ping') {
          channel.send(encodeMessage({ t: 'pong' }));
        }
      }
    });
    await new Promise<void>((resolve) => http.listen(0, '127.0.0.1', resolve));
    const port = (http.address() as AddressInfo).port;
    const socket = new WebSocket(`ws://127.0.0.1:${port}/`);
    await new Promise<void>((resolve) => socket.on('open', () => resolve()));
    const pipe = pipeFromWebSocket(socket as never);
    const { client } = await BridgeClient.connect(pipe, {
      identityPriv: randomBytes(32),
      psk,
      browser: 'test',
      name: 'test',
    });
    expect(client.hello.state).toBe('unlocked');
    const found = await client.find('https://github.com');
    expect(found.items).toHaveLength(1);
    const answer = await client.code('x1', 'https://github.com');
    expect(answer.code).toBe('424242');
    const [againFound, againCode] = await Promise.all([
      client.find('https://github.com'),
      client.code('x1', 'https://github.com'),
    ]);
    expect(againFound.items).toHaveLength(1);
    expect(againCode.code).toBe('424242');
    await client.ping();
    client.close();
    socket.close();
    http.close();
  });

  it('denied answers raise typed errors', async () => {
    const serverId = randomBytes(32);
    const psk = randomBytes(32);
    const http = createServer();
    const wss = new WebSocketServer({ server: http });
    wss.on('connection', async (ws: WebSocket) => {
      const pipe = pipeFromWebSocket(ws as never);
      const channel = await handshake({ pipe, initiator: false, identityPriv: serverId, psk }).catch(() => null);
      if (!channel) return ws.close();
      for (;;) {
        const frame = await channel.recv();
        if (frame === null) return;
        const message = parseMessage(frame);
        if (message?.t === 'hello') channel.send(encodeMessage({ t: 'hello', ver: 1, state: 'locked', comfort: 'ask' }));
        else if (message?.t === 'code') channel.send(encodeMessage({ t: 'denied', reason: 'unlinked' }));
      }
    });
    await new Promise<void>((resolve) => http.listen(0, '127.0.0.1', resolve));
    const port = (http.address() as AddressInfo).port;
    const socket = new WebSocket(`ws://127.0.0.1:${port}/`);
    await new Promise<void>((resolve) => socket.on('open', () => resolve()));
    const { client } = await BridgeClient.connect(pipeFromWebSocket(socket as never), {
      identityPriv: randomBytes(32),
      psk,
      browser: 'test',
      name: 'test',
    });
    await expect(client.code('x', 'https://x.com')).rejects.toMatchObject({ kind: 'denied', reason: 'notLinked' });
    client.close();
    socket.close();
    http.close();
  });
});
