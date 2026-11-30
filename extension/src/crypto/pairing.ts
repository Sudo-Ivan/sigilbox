import { wordlist } from './wordlist';
import { utf8, hkdfSha256, hex } from './primitives';

export function decodePairingWords(words: string[]): Uint8Array {
  if (words.length !== 6) throw new Error('need six words');
  const index = new Map<string, number>();
  for (let i = 0; i < wordlist.length; i++) index.set(wordlist[i]!, i);
  let value = 0n;
  for (const word of words) {
    const at = index.get(word);
    if (at === undefined) throw new Error('unknown word');
    value = (value << 11n) | BigInt(at);
  }
  const out = new Uint8Array(9);
  for (let i = 8; i >= 0; i--) {
    out[i] = Number(value & 0xffn);
    value >>= 8n;
  }
  if (value !== 0n) throw new Error('bad words');
  return out;
}

export function pairingPsk(secret: Uint8Array): Uint8Array {
  if (secret.length !== 9) throw new Error('bad pairing secret');
  return hkdfSha256(secret, new Uint8Array(0), utf8('sigilbox-pair-psk'));
}

function compareBytes(a: Uint8Array, b: Uint8Array): number {
  for (let i = 0; i < a.length && i < b.length; i++) {
    if (a[i] !== b[i]) return a[i]! - b[i]!;
  }
  return a.length - b.length;
}

// Matches peerBeaconKey in lib/sync/sync_service.dart.
export function peerBeaconKey(
  psk: Uint8Array,
  pubA: Uint8Array,
  pubB: Uint8Array,
): Uint8Array {
  const first = compareBytes(pubA, pubB) <= 0 ? pubA : pubB;
  const second = first === pubA ? pubB : pubA;
  return hkdfSha256(
    psk,
    new Uint8Array([...first, ...second]),
    utf8('sigilbox-beacon'),
  );
}

// Matches bridgeRoomId in lib/bridge/bridge_relay_client.dart.
export function bridgeRoomId(beaconKey: Uint8Array): string {
  const key = hkdfSha256(
    beaconKey,
    new Uint8Array(0),
    utf8('sigilbox-bridge-room'),
    16,
  );
  return hex(key);
}

export interface PairingPayload {
  words: string[];
  secret: Uint8Array;
  addresses: { host: string; port: number }[];
}

export function parsePairingUri(raw: string): PairingPayload {
  const uri = new URL(raw.trim());
  if (uri.protocol !== 'sigilbox-pair:' || uri.host !== 'v1') {
    throw new Error('not a pairing link');
  }
  const joined = uri.searchParams.get('w') ?? '';
  const words = joined.split('-');
  if (
    words.length !== 6 ||
    words.some((w) => w.length === 0 || w !== w.toLowerCase() || !/^[a-z]+$/.test(w))
  ) {
    throw new Error('bad pairing words');
  }
  const secret = decodePairingWords(words);
  const addresses: { host: string; port: number }[] = [];
  const where = uri.searchParams.get('a') ?? '';
  if (where.length > 0) {
    for (const part of where.split(',')) {
      if (/^wss?:\/\//.test(part)) {
        const parsed = new URL(part);
        if (parsed.protocol !== 'ws:' && parsed.protocol !== 'wss:') throw new Error('bad pairing address');
        const port = parseInt(parsed.port || (parsed.protocol === 'wss:' ? '443' : '80'), 10);
        if (!parsed.hostname || port < 1 || port > 65535) throw new Error('bad pairing address');
        addresses.push({ host: parsed.hostname, port });
        continue;
      }
      const match = /^([A-Za-z0-9.-]+):([0-9]{1,5})$/.exec(part);
      if (!match) throw new Error('bad pairing address');
      const port = parseInt(match[2]!, 10);
      if (port < 1 || port > 65535) throw new Error('bad pairing address');
      addresses.push({ host: match[1]!, port });
    }
  }
  return { words, secret, addresses };
}
