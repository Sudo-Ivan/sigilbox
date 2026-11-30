import { describe, it, expect, vi, beforeEach, afterEach } from 'vitest';
import { encryptKey, decryptKey, makeVerifier, checkVerifier, newSalt } from '../src/passcode';
import { randomBytes, hex } from '../src/crypto/primitives';
import { lockState } from '../src/lockout';

describe('passcode crypto', () => {
  it('round trips a key', async () => {
    const salt = newSalt();
    const key = randomBytes(32);
    const blob = await encryptKey('correct horse battery', salt, key);
    const back = await decryptKey('correct horse battery', salt, blob);
    expect(hex(back!)).toBe(hex(key));
  });
  it('wrong passcode returns null', async () => {
    const salt = newSalt();
    const blob = await encryptKey('right one', salt, randomBytes(32));
    expect(await decryptKey('wrong one', salt, blob)).toBeNull();
  });
  it('tampered blob returns null', async () => {
    const salt = newSalt();
    const key = randomBytes(32);
    const blob = await encryptKey('passcode', salt, key);
    const bytes = Uint8Array.from(blob.match(/../g)!.map((h) => parseInt(h, 16)));
    bytes[20]! ^= 1;
    const tampered = Array.from(bytes, (b) => b.toString(16).padStart(2, '0')).join('');
    expect(await decryptKey('passcode', salt, tampered)).toBeNull();
  });
  it('verifier accepts the right passcode only', async () => {
    const salt = newSalt();
    const verifier = await makeVerifier('the passcode', salt);
    expect(await checkVerifier('the passcode', salt, verifier)).toBe(true);
    expect(await checkVerifier('not it at all', salt, verifier)).toBe(false);
  });
  it('identity survives protect and unprotect without changing', async () => {
    const salt = newSalt();
    const identity = randomBytes(32);
    const blob = await encryptKey('passcode one', salt, identity);
    const restored = await decryptKey('passcode one', salt, blob);
    expect(hex(restored!)).toBe(hex(identity));
  });
});

describe('lockout', () => {
  beforeEach(() => vi.useFakeTimers());
  afterEach(() => vi.useRealTimers());
  it('locks out after five failures for thirty seconds', () => {
    const state = lockState();
    expect(state.locked()).toBe(false);
    for (let i = 0; i < 4; i++) state.failure();
    expect(state.locked()).toBe(false);
    state.failure();
    expect(state.locked()).toBe(true);
    expect(state.remainingMs()).toBeGreaterThan(29000);
    vi.advanceTimersByTime(31000);
    expect(state.locked()).toBe(false);
  });
  it('success resets the counter', () => {
    const state = lockState();
    state.failure();
    state.failure();
    state.success();
    state.failure();
    state.failure();
    expect(state.locked()).toBe(false);
  });
});
