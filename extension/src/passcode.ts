// Passcode protection for the extension identity key at rest. Opt-in. The
// key itself never changes when protection is added or removed, so pairing
// survives both directions.
import { pbkdf2 } from '@noble/hashes/pbkdf2';
import { sha256 } from '@noble/hashes/sha256';
import { randomBytes, utf8, hex, unhex, equal } from './crypto/primitives';

const ITERATIONS = 600000;

export function kdf(passcode: string, salt: Uint8Array): Uint8Array {
  return pbkdf2(sha256, utf8(passcode), salt, { c: ITERATIONS, dkLen: 32 });
}

export async function encryptKey(passcode: string, saltHex: string, key: Uint8Array): Promise<string> {
  const iv = randomBytes(12);
  const cryptoKey = await crypto.subtle.importKey('raw', kdf(passcode, unhex(saltHex)) as BufferSource, 'AES-GCM', false, ['encrypt']);
  const out = await crypto.subtle.encrypt({ name: 'AES-GCM', iv: iv as BufferSource }, cryptoKey, key as BufferSource);
  const blob = new Uint8Array(12 + out.byteLength);
  blob.set(iv, 0);
  blob.set(new Uint8Array(out), 12);
  return hex(blob);
}

export async function decryptKey(passcode: string, saltHex: string, blobHex: string): Promise<Uint8Array | null> {
  const blob = unhex(blobHex);
  if (blob.length < 13) return null;
  try {
    const cryptoKey = await crypto.subtle.importKey('raw', kdf(passcode, unhex(saltHex)) as BufferSource, 'AES-GCM', false, ['decrypt']);
    const out = await crypto.subtle.decrypt(
      { name: 'AES-GCM', iv: blob.slice(0, 12) as BufferSource },
      cryptoKey,
      blob.slice(12) as BufferSource,
    );
    return new Uint8Array(out);
  } catch {
    return null;
  }
}

// Verification token: encrypting a constant proves the passcode without
// storing a hash of it.
export async function makeVerifier(passcode: string, saltHex: string): Promise<string> {
  return encryptKey(passcode, saltHex, utf8('sigilbox-passcode-check'));
}

export async function checkVerifier(passcode: string, saltHex: string, verifierHex: string): Promise<boolean> {
  const plain = await decryptKey(passcode, saltHex, verifierHex);
  return plain !== null && equal(plain, utf8('sigilbox-passcode-check'));
}

export function newSalt(): string {
  return hex(randomBytes(16));
}
