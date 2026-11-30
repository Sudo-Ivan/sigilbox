// End-to-end interop client used by test/bridge_extension_interop_test.dart
// in the Flutter repo. Talks to the real Dart bridge server over a loopback
// WebSocket: pairing handshake, hello, find, code. Prints one JSON line.
import WebSocket from 'ws';
import { pipeFromWebSocket } from '../../src/protocol/ws_pipe';
import { BridgeClient } from '../../src/protocol/client';
import { decodePairingWords, pairingPsk } from '../../src/crypto/pairing';
import { randomBytes } from '../../src/crypto/primitives';
import { ed25519 } from '@noble/curves/ed25519';

async function main() {
  const [, , portText, wordsJoined] = process.argv;
  const port = parseInt(portText ?? '', 10);
  const words = (wordsJoined ?? '').split('-');
  const secret = decodePairingWords(words);
  const psk = pairingPsk(secret);
  const identityPriv = randomBytes(32);
  const url = `ws://127.0.0.1:${port}/`;
  const socket = new WebSocket(url, { origin: 'chrome-extension://sigilboxbridge' });
  socket.binaryType = 'arraybuffer';
  await new Promise<void>((resolve, reject) => {
    socket.addEventListener('open', () => resolve());
    socket.addEventListener('error', () => reject(new Error('connect failed')));
    setTimeout(() => reject(new Error('connect timeout')), 5000);
  });
  const pipe = pipeFromWebSocket(socket as never);
  const { client, confirmation, peerPub } = await BridgeClient.connect(pipe, {
    identityPriv,
    psk,
    browser: 'interop',
    name: 'interop test',
  });
  const found = await client.find('https://github.com');
  let code: string | null = null;
  if (found.items.length > 0) {
    const answer = await client.code(found.items[0]!.id, 'https://github.com', 30000);
    code = answer.code;
  }
  const out = {
    confirmation,
    peerPub: Buffer.from(peerPub).toString('hex'),
    identityPub: Buffer.from(ed25519.getPublicKey(identityPriv)).toString('hex'),
    state: client.hello.state,
    candidates: found.items,
    code,
  };
  process.stdout.write(JSON.stringify(out) + '\n');
  client.close();
  socket.close();
  process.exit(0);
}

main().catch((error) => {
  process.stdout.write(JSON.stringify({ error: String(error?.message ?? error) }) + '\n');
  process.exit(1);
});
