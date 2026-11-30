import { x25519, ed25519 } from '@noble/curves/ed25519';
import {
  utf8,
  concat,
  equal,
  sha256sum,
  hkdfSha256,
  hmacSha256,
  seal,
  open,
  randomBytes,
} from './primitives';

export const bridgeLabel = 'sigilbox-bridge-v1';
export const maxFrameBytes = 64 * 1024;

// A Pipe carries frame bodies. On WebSocket one binary message is exactly
// one frame body; the 4-byte length prefix of the raw socket transport only
// exists inside the app's pipe adapters.
export interface Pipe {
  send(body: Uint8Array): void;
  recv(): Promise<Uint8Array | null>;
  close(): void;
}

export interface Channel {
  send(plaintext: Uint8Array): void;
  recv(): Promise<Uint8Array | null>;
  close(): void;
  readonly peerPub: Uint8Array;
  readonly confirmation: string | null;
}

export interface HandshakeOptions {
  pipe: Pipe;
  initiator: boolean;
  identityPriv: Uint8Array;
  pinnedPeerPubs?: Uint8Array[];
  psk?: Uint8Array;
  label?: string;
  timeoutMs?: number;
  fixedEphemeralPriv?: Uint8Array;
  fixedNonce?: Uint8Array;
}

export class HandshakeError extends Error {}

function withTimeout<T>(promise: Promise<T>, ms: number): Promise<T> {
  return new Promise<T>((resolve, reject) => {
    const timer = setTimeout(() => reject(new HandshakeError('timeout')), ms);
    promise.then(
      (value) => {
        clearTimeout(timer);
        resolve(value);
      },
      (error) => {
        clearTimeout(timer);
        reject(error);
      },
    );
  });
}

async function recvOrFail(pipe: Pipe): Promise<Uint8Array> {
  const frame = await pipe.recv();
  if (frame === null) throw new HandshakeError('closed');
  return frame;
}

export async function handshake(options: HandshakeOptions): Promise<Channel> {
  return withTimeout(runHandshake(options), options.timeoutMs ?? 10000);
}

async function runHandshake(options: HandshakeOptions): Promise<Channel> {
  const label = utf8(options.label ?? bridgeLabel);
  const pipe = options.pipe;
  const initiator = options.initiator;
  const ephPriv = options.fixedEphemeralPriv ?? randomBytes(32);
  const ephPub = x25519.getPublicKey(ephPriv);
  const nonce = options.fixedNonce ?? randomBytes(16);
  let eI: Uint8Array;
  let nI: Uint8Array;
  let eR: Uint8Array;
  let nR: Uint8Array;
  if (initiator) {
    pipe.send(concat(new Uint8Array([1]), ephPub, nonce));
    const reply = await recvOrFail(pipe);
    if (reply.length !== 48) throw new HandshakeError('bad reply');
    eI = ephPub;
    nI = nonce;
    eR = reply.slice(0, 32);
    nR = reply.slice(32, 48);
  } else {
    const hello = await recvOrFail(pipe);
    if (hello.length !== 49 || hello[0] !== 1) throw new HandshakeError('bad hello');
    eI = hello.slice(1, 33);
    nI = hello.slice(33, 49);
    eR = ephPub;
    nR = nonce;
    pipe.send(concat(ephPub, nonce));
  }
  const peerEph = initiator ? eR : eI;
  const dh = x25519.getSharedSecret(ephPriv, peerEph);
  if (dh.every((b) => b === 0)) throw new HandshakeError('null shared secret');
  const transcript = sha256sum(concat(label, new Uint8Array([1]), eI, nI, eR, nR));
  const salt = options.psk ? concat(transcript, options.psk) : transcript;
  const expand = (info: string) => hkdfSha256(dh, salt, utf8(info));
  const labelText = options.label ?? bridgeLabel;
  const kIR = expand(`${labelText}|i2r`);
  const kRI = expand(`${labelText}|r2i`);
  let confirmation: string | null = null;
  if (options.psk) {
    const confirmKey = hkdfSha256(dh, salt, utf8('confirm'));
    const value = new DataView(confirmKey.buffer, confirmKey.byteOffset).getUint32(0);
    confirmation = (value % 10000).toString().padStart(4, '0');
  }
  const staticPub = ed25519.getPublicKey(options.identityPriv);
  const role = initiator ? 'I' : 'R';
  const peerRole = initiator ? 'R' : 'I';
  const signature = ed25519.sign(
    concat(label, utf8('auth'), utf8(role), transcript),
    options.identityPriv,
  );
  const auth: number[] = [...staticPub, ...signature];
  if (options.psk) {
    const mac = hmacSha256(
      options.psk,
      concat(utf8('pair'), utf8(role), transcript, staticPub),
    );
    auth.push(...mac);
  }
  const sendKey = initiator ? kIR : kRI;
  const recvKey = initiator ? kRI : kIR;
  const sendDirection = initiator ? 'i2r' : 'r2i';
  const recvDirection = initiator ? 'r2i' : 'i2r';
  pipe.send(await seal(sendKey, 0, new Uint8Array(auth), sendDirection));
  const peerFrame = await recvOrFail(pipe);
  const peerAuth = await open(recvKey, 0, peerFrame, recvDirection).catch(() => {
    throw new HandshakeError('bad auth frame');
  });
  const expected = options.psk ? 128 : 96;
  if (peerAuth.length !== expected) throw new HandshakeError('bad auth length');
  const theirPub = peerAuth.slice(0, 32);
  const theirSig = peerAuth.slice(32, 96);
  let valid = true;
  if (options.psk) {
    const expectedMac = hmacSha256(
      options.psk,
      concat(utf8('pair'), utf8(peerRole), transcript, theirPub),
    );
    if (!equal(expectedMac, peerAuth.slice(96, 128))) valid = false;
  } else if (
    !(options.pinnedPeerPubs ?? []).some((pinned) => equal(pinned, theirPub))
  ) {
    valid = false;
  }
  try {
    const sigOk = ed25519.verify(
      theirSig,
      concat(label, utf8('auth'), utf8(peerRole), transcript),
      theirPub,
    );
    if (!sigOk) valid = false;
  } catch {
    valid = false;
  }
  if (!valid) throw new HandshakeError('peer authentication failed');
  let sendCounter = 1;
  let recvCounter = 1;
  let closed = false;
  // Sends are chained so frames go out in call order even though sealing is
  // async. The chain also serializes counter assignment with encryption.
  let chain: Promise<unknown> = Promise.resolve();
  return {
    peerPub: theirPub,
    confirmation,
    send(plaintext: Uint8Array) {
      if (closed) throw new HandshakeError('closed');
      const counter = sendCounter++;
      chain = chain.then(async () => {
        const body = await seal(sendKey, counter, plaintext, sendDirection);
        if (!closed) pipe.send(body);
      });
    },
    async recv(): Promise<Uint8Array | null> {
      const frame = await pipe.recv();
      if (frame === null) return null;
      const counter = recvCounter++;
      return open(recvKey, counter, frame, recvDirection);
    },
    close() {
      if (closed) return;
      closed = true;
      sendKey.fill(0);
      recvKey.fill(0);
      pipe.close();
    },
  };
}

export function ed25519KeyFromSeed(seed: Uint8Array): {
  priv: Uint8Array;
  pub: Uint8Array;
} {
  return { priv: seed, pub: ed25519.getPublicKey(seed) };
}
