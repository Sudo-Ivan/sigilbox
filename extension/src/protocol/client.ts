import { handshake } from '../crypto/handshake';
import type { Channel, Pipe } from '../crypto/handshake';
import { encodeMessage, parseMessage } from './messages';
import type { BridgeMessage, Candidate } from './messages';

export class BridgeError extends Error {
  constructor(
    message: string,
    readonly kind:
      | 'connect'
      | 'handshake'
      | 'denied'
      | 'timeout'
      | 'closed'
      | 'protocol' = 'protocol',
    readonly reason?: string,
  ) {
    super(message);
  }
}

export interface ClientOptions {
  identityPriv: Uint8Array;
  pinnedAppPub?: Uint8Array;
  psk?: Uint8Array;
  browser: string;
  name: string;
  requestTimeoutMs?: number;
}

// The bridge client speaks one JSON message per encrypted frame. WebSocket
// binary messages carry frame bodies directly, matching the Dart ws_pipe.
export class BridgeClient {
  private constructor(
    readonly channel: Channel,
    readonly hello: { state: string; comfort: string },
  ) {}

  static async connect(
    pipe: Pipe,
    options: ClientOptions,
  ): Promise<{ client: BridgeClient; confirmation: string | null; peerPub: Uint8Array }> {
    let channel: Channel;
    try {
      channel = await handshake({
        pipe,
        initiator: true,
        identityPriv: options.identityPriv,
        pinnedPeerPubs: options.pinnedAppPub ? [options.pinnedAppPub] : undefined,
        psk: options.psk,
      });
    } catch {
      throw new BridgeError('handshake failed', 'handshake');
    }
    channel.send(
      encodeMessage({ t: 'hello', ver: 1, browser: options.browser, name: options.name }),
    );
    let reply: BridgeMessage | null;
    try {
      reply = await read(channel, options.requestTimeoutMs ?? 5000);
    } catch (error) {
      channel.close();
      throw error;
    }
    if (!reply || reply.t !== 'hello' || reply.ver !== 1) {
      channel.close();
      throw new BridgeError('bad hello from app', 'protocol');
    }
    const client = new BridgeClient(channel, {
      state: 'state' in reply && reply.state ? reply.state : 'unlocked',
      comfort: 'comfort' in reply && reply.comfort ? reply.comfort : 'ask',
    });
    return { client, confirmation: channel.confirmation, peerPub: channel.peerPub };
  }

  find(origin: string, timeoutMs = 5000): Promise<{ items: Candidate[]; canLink: boolean }> {
    return this.enqueue(() => this.findNow(origin, timeoutMs));
  }

  private async findNow(origin: string, timeoutMs = 5000): Promise<{ items: Candidate[]; canLink: boolean }> {
    this.channel.send(encodeMessage({ t: 'find', origin }));
    const reply = await this.readAny(timeoutMs);
    if (reply.t === 'denied') throw new BridgeError('denied', 'denied', reply.reason);
    if (reply.t === 'candidates') {
      return { items: reply.items, canLink: reply.canLink === true };
    }
    throw new BridgeError('unexpected reply', 'protocol');
  }

  code(id: string, origin: string, timeoutMs = 30000): Promise<{ code: string; validFor: number }> {
    return this.enqueue(() => this.codeNow(id, origin, timeoutMs));
  }

  private async codeNow(id: string, origin: string, timeoutMs = 30000): Promise<{ code: string; validFor: number }> {
    this.channel.send(encodeMessage({ t: 'code', id, origin }));
    const reply = await this.readAny(timeoutMs);
    if (reply.t === 'code' && reply.code) {
      return { code: reply.code, validFor: reply.validFor ?? 0 };
    }
    if (reply.t === 'denied') {
      throw new BridgeError('denied', 'denied', reply.reason);
    }
    throw new BridgeError('unexpected reply', 'protocol');
  }

  link(origin: string, account?: string, timeoutMs = 120000): Promise<string> {
    return this.enqueue(() => this.linkNow(origin, account, timeoutMs));
  }

  private async linkNow(origin: string, account?: string, timeoutMs = 120000): Promise<string> {
    this.channel.send(encodeMessage(account ? { t: 'link', origin, account } : { t: 'link', origin }));
    const reply = await this.readAny(timeoutMs);
    if (reply.t === 'linked' && reply.account) return reply.account;
    if (reply.t === 'denied') {
      throw new BridgeError('denied', 'denied', reply.reason);
    }
    throw new BridgeError('unexpected reply', 'protocol');
  }

  ping(timeoutMs = 3000): Promise<void> {
    return this.enqueue(() => this.pingNow(timeoutMs));
  }

  private async pingNow(timeoutMs = 3000): Promise<void> {
    this.channel.send(encodeMessage({ t: 'ping' }));
    const reply = await this.readAny(timeoutMs);
    if (reply.t !== 'pong') throw new BridgeError('no pong', 'protocol');
  }

  private queue: Promise<unknown> = Promise.resolve();

  private enqueue<T>(operation: () => Promise<T>): Promise<T> {
    const run = this.queue.then(operation);
    this.queue = run.then(
      () => undefined,
      () => undefined,
    );
    return run;
  }

  private reading = false;

  private async readAny(timeoutMs: number): Promise<BridgeMessage> {
    if (this.reading) throw new BridgeError('concurrent reads unsupported', 'protocol');
    this.reading = true;
    try {
      const message = await read(this.channel, timeoutMs);
      if (!message) throw new BridgeError('closed', 'closed');
      return message;
    } finally {
      this.reading = false;
    }
  }

  close() {
    this.channel.close();
  }
}

async function read(channel: Channel, timeoutMs: number): Promise<BridgeMessage | null> {
  let timer: ReturnType<typeof setTimeout> | undefined;
  const frame = await Promise.race([
    channel.recv(),
    new Promise<null>((_, reject) => {
      timer = setTimeout(() => reject(new BridgeError('timeout', 'timeout')), timeoutMs);
    }),
  ]).finally(() => {
    if (timer) clearTimeout(timer);
  });
  if (frame === null) return null;
  const message = parseMessage(frame);
  if (!message) throw new BridgeError('bad message', 'protocol');
  return message;
}
