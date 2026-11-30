import { describe, it, expect } from 'vitest';
import { readFileSync } from 'node:fs';
import { handshake } from '../src/crypto/handshake';
import type { Pipe } from '../src/crypto/handshake';
import { unhex, hex, utf8, seal } from '../src/crypto/primitives';
import {
  decodePairingWords,
  pairingPsk,
  peerBeaconKey,
  bridgeRoomId,
  parsePairingUri,
} from '../src/crypto/pairing';

const vectors = JSON.parse(
  readFileSync(new URL('./vectors/handshake.json', import.meta.url), 'utf8'),
) as Record<string, any>;

// A scripted pipe replays the exact Dart frames and records what we send.
class ScriptPipe implements Pipe {
  sent: Uint8Array[] = [];
  private queue: Uint8Array[];
  closed = false;
  constructor(incoming: Uint8Array[]) {
    this.queue = [...incoming];
  }
  send(body: Uint8Array) {
    this.sent.push(body);
  }
  async recv(): Promise<Uint8Array | null> {
    const next = this.queue.shift();
    return next ?? null;
  }
  close() {
    this.closed = true;
  }
}

async function runScenario(name: 'pinned' | 'pairing') {
  const v = vectors[name];
  const psk = v.psk ? unhex(v.psk) : undefined;
  // Replay as the initiator (the extension role). Incoming frames are the
  // responder's hello reply and auth frame, then the responder data frames.
  const pipe = new ScriptPipe([
    unhex(v.replyFrame),
    unhex(v.authResponder.frame),
    ...v.dataR2I.map((d: any) => unhex(d.frame)),
  ]);
  const channel = await handshake({
    pipe,
    initiator: true,
    identityPriv: unhex(v.initiatorStaticPriv),
    pinnedPeerPubs: psk ? undefined : [unhex(v.responderStaticPub)],
    psk,
    fixedEphemeralPriv: unhex(v.initiatorEphemeralPriv),
    fixedNonce: unhex(v.initiatorNonce),
  });
  return { v, pipe, channel, psk };
}

describe('handshake vectors', () => {
  for (const name of ['pinned', 'pairing'] as const) {
    it(`${name} mode reproduces every byte`, async () => {
      const { v, pipe, channel } = await runScenario(name);
      expect(hex(pipe.sent[0]!)).toBe(v.helloFrame);
      expect(hex(pipe.sent[1]!)).toBe(v.authInitiator.frame);
      expect(hex(channel.peerPub)).toBe(v.responderStaticPub);
      if (name === 'pairing') {
        expect(channel.confirmation).toBe(v.confirmation);
      }
      // Data frames: send ours and compare bytes.
      for (const [index, data] of v.dataI2R.entries()) {
        channel.send(utf8(data.plain));
        await new Promise((resolve) => setTimeout(resolve, 10));
        expect(hex(pipe.sent[2 + index]!)).toBe(data.frame);
      }
      // Decrypt the Dart responder frames.
      for (const data of v.dataR2I) {
        const plain = await channel.recv();
        expect(new TextDecoder().decode(plain!)).toBe(data.plain);
      }
    });

    it(`${name} mode as responder reproduces every byte`, async () => {
      const v = vectors[name];
      const psk = v.psk ? unhex(v.psk) : undefined;
      const pipe = new ScriptPipe([
        unhex(v.helloFrame),
        unhex(v.authInitiator.frame),
        ...v.dataI2R.map((d: any) => unhex(d.frame)),
      ]);
      const channel = await handshake({
        pipe,
        initiator: false,
        identityPriv: unhex(v.responderStaticPriv),
        pinnedPeerPubs: psk ? undefined : [unhex(v.initiatorStaticPub)],
        psk,
        fixedEphemeralPriv: unhex(v.responderEphemeralPriv),
        fixedNonce: unhex(v.responderNonce),
      });
      expect(hex(pipe.sent[0]!)).toBe(v.replyFrame);
      expect(hex(pipe.sent[1]!)).toBe(v.authResponder.frame);
      if (name === 'pairing') {
        expect(channel.confirmation).toBe(v.confirmation);
      }
      for (const [index, data] of v.dataR2I.entries()) {
        channel.send(utf8(data.plain));
        await new Promise((resolve) => setTimeout(resolve, 10));
        expect(hex(pipe.sent[2 + index]!)).toBe(data.frame);
      }
      for (const data of v.dataI2R) {
        const plain = await channel.recv();
        expect(new TextDecoder().decode(plain!)).toBe(data.plain);
      }
    });
  }

  it('rejects the bad-signature vector', async () => {
    const v = vectors.pinned;
    const badFrame = await seal(
      unhex(v.keyI2R),
      0,
      unhex(v.badSignatureAuth),
      'i2r',
    );
    const pipe = new ScriptPipe([unhex(v.replyFrame), badFrame]);
    await expect(
      handshake({
        pipe,
        initiator: true,
        identityPriv: unhex(v.initiatorStaticPriv),
        pinnedPeerPubs: [unhex(v.responderStaticPub)],
        fixedEphemeralPriv: unhex(v.initiatorEphemeralPriv),
        fixedNonce: unhex(v.initiatorNonce),
      }),
    ).rejects.toThrow();
  });

  it('rejects an unpinned peer in pinned mode', async () => {
    const v = vectors.pinned;
    const pipe = new ScriptPipe([unhex(v.replyFrame), unhex(v.authResponder.frame)]);
    await expect(
      handshake({
        pipe,
        initiator: true,
        identityPriv: unhex(v.initiatorStaticPriv),
        pinnedPeerPubs: [unhex(v.initiatorStaticPub)],
        fixedEphemeralPriv: unhex(v.initiatorEphemeralPriv),
        fixedNonce: unhex(v.initiatorNonce),
      }),
    ).rejects.toThrow();
  });

  it('rejects a tampered data frame', async () => {
    const v = vectors.pinned;
    const frame = unhex(v.dataR2I[0].frame);
    frame[3]! ^= 1;
    const pipe = new ScriptPipe([
      unhex(v.replyFrame),
      unhex(v.authResponder.frame),
      frame,
    ]);
    const channel = await handshake({
      pipe,
      initiator: true,
      identityPriv: unhex(v.initiatorStaticPriv),
      pinnedPeerPubs: [unhex(v.responderStaticPub)],
      fixedEphemeralPriv: unhex(v.initiatorEphemeralPriv),
      fixedNonce: unhex(v.initiatorNonce),
    });
    await expect(channel.recv()).rejects.toThrow();
  });

});

describe('pairing code vectors', () => {
  it('decodes six words to the secret', () => {
    const code = vectors.pairingCode;
    const secret = decodePairingWords(code.words);
    expect(hex(secret)).toBe(code.secret);
  });

  it('derives the psk', () => {
    const code = vectors.pairingCode;
    const psk = pairingPsk(unhex(code.secret));
    expect(hex(psk)).toBe(code.psk);
  });

  it('derives the beacon key and room id', () => {
    const code = vectors.pairingCode;
    const beacon = peerBeaconKey(
      unhex(code.psk),
      unhex(code.beaconKeyPubs[0]),
      unhex(code.beaconKeyPubs[1]),
    );
    expect(hex(beacon)).toBe(code.beaconKey);
    expect(bridgeRoomId(beacon)).toBe(code.roomId);
  });

  it('parses websocket pairing links from qr payloads', () => {
    const words = vectors.pairingCode.words.join('-');
    const payload = `sigilbox-pair://v1?w=${words}&a=${encodeURIComponent('ws://192.168.1.20:47892')}`;
    const parsed = parsePairingUri(payload);
    expect(parsed.words).toEqual(vectors.pairingCode.words);
    expect(parsed.addresses).toEqual([{ host: '192.168.1.20', port: 47892 }]);
  });

  it('rejects unknown words and wrong counts', () => {
    expect(() => decodePairingWords(['nope', 'nope', 'nope', 'nope', 'nope', 'nope'])).toThrow();
    expect(() => decodePairingWords(vectors.pairingCode.words.slice(0, 5))).toThrow();
  });
});
