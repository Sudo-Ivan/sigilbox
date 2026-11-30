// End-to-end interop client used by the Dart interop tests.
// Mode default: pairing over loopback. Mode 'relay': pair over loopback,
// then reconnect through the relay room in pinned mode with the same
// identity and run find/code there.
import WebSocket from 'ws';
import { pipeFromWebSocket } from '../../src/protocol/ws_pipe';
import { BridgeClient } from '../../src/protocol/client';
import { decodePairingWords, pairingPsk, peerBeaconKey, bridgeRoomId } from '../../src/crypto/pairing';
import { randomBytes, hex } from '../../src/crypto/primitives';
import { ed25519 } from '@noble/curves/ed25519';

async function openSocket(url: string): Promise<WebSocket> {
  const socket = new WebSocket(url, { origin: 'chrome-extension://sigilboxbridge' });
  socket.binaryType = 'arraybuffer';
  await new Promise<void>((resolve, reject) => {
    socket.addEventListener('open', () => resolve());
    socket.addEventListener('error', () => reject(new Error('connect failed')));
    setTimeout(() => reject(new Error('connect timeout')), 5000);
  });
  return socket;
}

async function main() {
  const [, , portText, wordsJoined, mode, relayBase] = process.argv;
  const port = parseInt(portText ?? '', 10);
  const words = (wordsJoined ?? '').split('-');
  const secret = decodePairingWords(words);
  const psk = pairingPsk(secret);
  const identityPriv = randomBytes(32);
  const identityPub = ed25519.getPublicKey(identityPriv);

  const first = await openSocket(`ws://127.0.0.1:${port}/`);
  const pairing = await BridgeClient.connect(pipeFromWebSocket(first as never), {
    identityPriv,
    psk,
    browser: 'interop',
    name: 'interop test',
  });
  const appPub = pairing.peerPub;
  const confirmation = pairing.confirmation;

  let client = pairing.client;
  let socket: WebSocket = first;
  if (mode === 'relay' && relayBase) {
    pairing.client.close();
    first.close();
    const beacon = peerBeaconKey(psk, identityPub, appPub);
    const room = bridgeRoomId(beacon);
    const roomUrl = `${relayBase.replace(/\/$/, '')}/r/${room}`;
    await new Promise((resolve) => setTimeout(resolve, 1500));
    socket = await openSocket(roomUrl);
    const pinned = await BridgeClient.connect(pipeFromWebSocket(socket as never), {
      identityPriv,
      pinnedAppPub: appPub,
      browser: 'interop',
      name: 'interop test',
    });
    client = pinned.client;
  }

  const found = await client.find('https://github.com');
  let code: string | null = null;
  if (found.items.length > 0) {
    const answer = await client.code(found.items[0]!.id, 'https://github.com', 30000);
    code = answer.code;
  }
  const out = {
    confirmation,
    peerPub: hex(appPub),
    identityPub: hex(identityPub),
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
