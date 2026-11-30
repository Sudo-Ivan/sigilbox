import { describe, it, expect } from 'vitest';
import { validateBridgeUrl, relayBaseUrl, relayRoomUrl, isPrivateOrLoopback } from '../src/protocol/url';

describe('url validation', () => {
  it('accepts loopback and private ws', () => {
    expect(validateBridgeUrl('ws://127.0.0.1:47892')).toContain('127.0.0.1');
    expect(validateBridgeUrl('ws://192.168.1.20:47892')).toBeTruthy();
    expect(validateBridgeUrl('ws://10.0.0.5:1')).toBeTruthy();
    expect(validateBridgeUrl('ws://[::1]:47892')).toBeTruthy();
    expect(validateBridgeUrl('ws://localhost:47892')).toBeTruthy();
  });
  it('rejects public ws and non-ws schemes', () => {
    expect(() => validateBridgeUrl('ws://8.8.8.8:47892')).toThrow();
    expect(() => validateBridgeUrl('ws://example.com')).toThrow();
    expect(() => validateBridgeUrl('http://127.0.0.1')).toThrow();
    expect(() => validateBridgeUrl('not a url')).toThrow();
  });
  it('accepts wss anywhere, rejects credentials and junk', () => {
    expect(validateBridgeUrl('wss://relay.example.com')).toBeTruthy();
    expect(() => validateBridgeUrl('wss://user:pw@relay.example.com')).toThrow();
    expect(() => validateBridgeUrl('ws://127.0.0.1:47892/evil')).toThrow();
    expect(() => validateBridgeUrl('ws://127.0.0.1:47892?x=1')).toThrow();
  });
  it('rejects relay room paths in settings and strips legacy saved rooms', () => {
    const roomPath = '/r/' + 'a'.repeat(32);
    expect(() => validateBridgeUrl('wss://relay.example.com' + roomPath)).toThrow();
    expect(relayBaseUrl('wss://relay.example.com' + roomPath)).toBe('wss://relay.example.com');
  });
  it('builds room urls and checks private hosts', () => {
    expect(relayRoomUrl('wss://r.example.com/', 'ab'.repeat(16))).toBe('wss://r.example.com/r/' + 'ab'.repeat(16));
    expect(() => relayRoomUrl('wss://r.example.com', 'xyz')).toThrow();
    expect(isPrivateOrLoopback('172.16.0.1')).toBe(true);
    expect(isPrivateOrLoopback('172.32.0.1')).toBe(false);
  });
});
