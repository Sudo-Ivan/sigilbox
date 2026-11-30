import { describe, it, expect, beforeAll, afterAll } from 'vitest';
import WebSocket from 'ws';
import { server } from '../src/server.ts';
import type { AddressInfo } from 'node:net';

process.env.RELAY_TEST = '1';
const room = 'a'.repeat(32);
let port = 0;

beforeAll(async () => {
  await new Promise<void>((resolve) => server.listen(0, '127.0.0.1', resolve));
  port = (server.address() as AddressInfo).port;
});

afterAll(async () => {
  await new Promise((resolve) => server.close(resolve));
});

function connect(path: string): Promise<WebSocket> {
  return new Promise((resolve, reject) => {
    const ws = new WebSocket(`ws://127.0.0.1:${port}${path}`);
    ws.on('open', () => resolve(ws));
    ws.on('error', reject);
  });
}

function connectRaw(path: string): Promise<{ status: number }> {
  return new Promise((resolve) => {
    const ws = new WebSocket(`ws://127.0.0.1:${port}${path}`);
    ws.on('open', () => resolve({ status: 101 }));
    ws.on('error', (error) => resolve({ status: /404/.test(error.message) ? 404 : /409/.test(error.message) ? 409 : 0 }));
    ws.on('unexpected-response', (_req, res) => resolve({ status: res.statusCode ?? 0 }));
  });
}

describe('relay', () => {
  it('healthz answers counts', async () => {
    const res = await fetch(`http://127.0.0.1:${port}/healthz`);
    expect(res.status).toBe(200);
    const body = await res.json() as { ok: boolean };
    expect(body.ok).toBe(true);
  });

  it('bad paths get 404', async () => {
    expect((await connectRaw('/')).status).toBe(404);
    expect((await connectRaw('/r/xyz')).status).toBe(404);
    expect((await connectRaw('/r/' + 'a'.repeat(31))).status).toBe(404);
  });

  it('first socket waits, second pipes both ways', async () => {
    const id = 'b'.repeat(32);
    const one = await connect(`/r/${id}`);
    const two = await connect(`/r/${id}`);
    const got = new Promise<Buffer>((resolve) => two.on('message', (d: Buffer) => resolve(d)));
    one.send(Buffer.from('hello'));
    expect((await got).toString()).toBe('hello');
    const back = new Promise<Buffer>((resolve) => one.on('message', (d: Buffer) => resolve(d)));
    two.send(Buffer.from('reply'));
    expect((await back).toString()).toBe('reply');
    one.close();
    two.close();
  });

  it('third socket is rejected', async () => {
    const id = 'c'.repeat(32);
    const one = await connect(`/r/${id}`);
    const two = await connect(`/r/${id}`);
    expect((await connectRaw(`/r/${id}`)).status).toBe(409);
    one.close();
    two.close();
  });

  it('oversize message closes the sender', async () => {
    const id = 'd'.repeat(32);
    const one = await connect(`/r/${id}`);
    const two = await connect(`/r/${id}`);
    const closed = new Promise<number>((resolve) => one.on('close', (code: number) => resolve(code)));
    one.send(Buffer.alloc(64 * 1024 + 1));
    expect(await closed).toBe(1009);
    two.close();
  });

  it('when one side leaves the room closes', async () => {
    const id = 'e'.repeat(32);
    const one = await connect(`/r/${id}`);
    const two = await connect(`/r/${id}`);
    const closed = new Promise<number>((resolve) => two.on('close', (code: number) => resolve(code)));
    one.close();
    expect([1000, 1001, 1005, 1006]).toContain(await closed);
  });
});
