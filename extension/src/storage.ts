// Persistent state in storage.local, plus the optional passcode protection.
// The identity key and the pinned app key are not secrets in the web-of-trust
// sense (they authenticate this browser), but the passcode option encrypts
// them at rest for shared machines.

import { randomBytes, hex, unhex } from './crypto/primitives';
import { pbkdf2 } from '@noble/hashes/pbkdf2';
import { sha256 } from '@noble/hashes/sha256';
import { utf8 } from './crypto/primitives';

export interface StoredState {
  identityPriv?: string;
  pinnedAppPub?: string;
  bridgeUrl?: string;
  relayUrl?: string;
  suggestOnLoad?: boolean;
  passcodeProtected?: boolean;
  passcodeSalt?: string;
  beaconRoom?: string;
  encryptedIdentity?: string;
  encryptedPin?: string;
}

export async function storageGet(keys: (keyof StoredState)[]): Promise<StoredState> {
  return (await (chrome.storage.local.get as (k: string[]) => Promise<Record<string, unknown>>)(keys as string[])) as StoredState;
}

export function storageSet(values: Partial<StoredState>): Promise<void> {
  return chrome.storage.local.set(values);
}

export async function protectWithPasscode(
  passcode: string,
  identityPriv: Uint8Array,
  pinnedAppPub: Uint8Array,
): Promise<{ salt: string; encIdentity: string; encPin: string }> {
  const salt = randomBytes(16);
  const key = pbkdf2(sha256, utf8(passcode), salt, { c: 600000, dkLen: 32 });
  const encIdentity = await aesEncrypt(key, identityPriv);
  const encPin = await aesEncrypt(key, pinnedAppPub);
  return { salt: hex(salt), encIdentity: hex(encIdentity), encPin: hex(encPin) };
}

export async function unprotect(
  passcode: string,
  saltHex: string,
  encHex: string,
): Promise<Uint8Array | null> {
  const key = pbkdf2(sha256, utf8(passcode), unhex(saltHex), { c: 600000, dkLen: 32 });
  return aesDecrypt(key, unhex(encHex));
}

async function aesEncrypt(key: Uint8Array, plain: Uint8Array): Promise<Uint8Array> {
  const iv = randomBytes(12);
  const cryptoKey = await crypto.subtle.importKey('raw', key as BufferSource, 'AES-GCM', false, ['encrypt']);
  const out = await crypto.subtle.encrypt({ name: 'AES-GCM', iv: iv as BufferSource }, cryptoKey, plain as BufferSource);
  const result = new Uint8Array(12 + out.byteLength);
  result.set(iv, 0);
  result.set(new Uint8Array(out), 12);
  return result;
}

async function aesDecrypt(key: Uint8Array, blob: Uint8Array): Promise<Uint8Array | null> {
  try {
    const cryptoKey = await crypto.subtle.importKey('raw', key as BufferSource, 'AES-GCM', false, ['decrypt']);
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
