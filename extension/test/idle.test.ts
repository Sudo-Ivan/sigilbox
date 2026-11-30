import { describe, it, expect } from 'vitest';
import { connectionIdleMs, idleExpired } from '../src/idle';

describe('connection idle limit', () => {
  it('is two minutes', () => {
    expect(connectionIdleMs).toBe(120000);
  });
  it('stays open while the extension was used recently', () => {
    expect(idleExpired(1000, 1000 + connectionIdleMs - 1)).toBe(false);
  });
  it('closes once the limit has passed', () => {
    expect(idleExpired(1000, 1000 + connectionIdleMs)).toBe(true);
    expect(idleExpired(1000, 1000 + connectionIdleMs * 5)).toBe(true);
  });
  it('takes a custom limit', () => {
    expect(idleExpired(0, 500, 400)).toBe(true);
    expect(idleExpired(0, 300, 400)).toBe(false);
  });
});
