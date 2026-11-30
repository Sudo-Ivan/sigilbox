import { sha256 } from '@noble/hashes/sha256';
import { hmac } from '@noble/hashes/hmac';
import { hkdf } from '@noble/hashes/hkdf';

export function utf8(text: string): Uint8Array {
  return new TextEncoder().encode(text);
}

export function concat(...parts: Uint8Array[]): Uint8Array {
  const out = new Uint8Array(parts.reduce((n, p) => n + p.length, 0));
  let at = 0;
  for (const part of parts) {
    out.set(part, at);
    at += part.length;
  }
  return out;
}

export function hex(bytes: Uint8Array): string {
  return Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
}

export function unhex(text: string): Uint8Array {
  if (text.length % 2 !== 0) throw new Error('bad hex');
  const out = new Uint8Array(text.length / 2);
  for (let i = 0; i < out.length; i++) {
    out[i] = parseInt(text.slice(i * 2, i * 2 + 2), 16);
  }
  return out;
}

export function equal(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  let diff = 0;
  for (let i = 0; i < a.length; i++) diff |= a[i]! ^ b[i]!;
  return diff === 0;
}

export function sha256sum(data: Uint8Array): Uint8Array {
  return sha256(data);
}

export function hkdfSha256(
  ikm: Uint8Array,
  salt: Uint8Array,
  info: Uint8Array,
  length = 32,
): Uint8Array {
  return hkdf(sha256, ikm, salt.length === 0 ? undefined : salt, info, length);
}

export function hmacSha256(key: Uint8Array, data: Uint8Array): Uint8Array {
  return hmac(sha256, key, data);
}

function frameNonce(counter: number): Uint8Array {
  const nonce = new Uint8Array(12);
  const view = new DataView(nonce.buffer);
  view.setUint32(4, Math.floor(counter / 0x100000000));
  view.setUint32(8, counter >>> 0);
  return nonce;
}

async function importKey(key: Uint8Array): Promise<CryptoKey> {
  return crypto.subtle.importKey('raw', key as BufferSource, 'AES-GCM', false, [
    'encrypt',
    'decrypt',
  ]);
}

// Matches lib/sync/sync_channel.dart: the aad is the 4-byte big-endian
// ciphertext length (plaintext length + 16) followed by the direction label.
export async function seal(
  key: Uint8Array,
  counter: number,
  plaintext: Uint8Array,
  direction: string,
): Promise<Uint8Array> {
  const header = new Uint8Array(4);
  new DataView(header.buffer).setUint32(0, plaintext.length + 16);
  const aad = concat(header, utf8(direction));
  const out = await crypto.subtle.encrypt(
    { name: 'AES-GCM', iv: frameNonce(counter), additionalData: aad as BufferSource },
    await importKey(key),
    plaintext as BufferSource,
  );
  return new Uint8Array(out);
}

export async function open(
  key: Uint8Array,
  counter: number,
  ciphertext: Uint8Array,
  direction: string,
): Promise<Uint8Array> {
  if (ciphertext.length < 16) throw new Error('short frame');
  const header = new Uint8Array(4);
  new DataView(header.buffer).setUint32(0, ciphertext.length);
  const aad = concat(header, utf8(direction));
  try {
    const out = await crypto.subtle.decrypt(
      { name: 'AES-GCM', iv: frameNonce(counter), additionalData: aad as BufferSource },
      await importKey(key),
      ciphertext as BufferSource,
    );
    return new Uint8Array(out);
  } catch {
    throw new Error('channel authentication failed');
  }
}

export function randomBytes(length: number): Uint8Array {
  const out = new Uint8Array(length);
  crypto.getRandomValues(out);
  return out;
}
