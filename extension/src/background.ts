// Owns the single bridge connection. Runs as an MV3 service worker on
// Chrome and an event page background on Firefox, so everything is lazy:
// the socket connects on demand and state survives worker restarts through
// storage.local. The page origin always comes from tab.url, never from
// content.
import { pipeFromWebSocket } from './protocol/ws_pipe';
import { BridgeClient, BridgeError } from './protocol/client';
import { decodePairingWords, pairingPsk, peerBeaconKey, bridgeRoomId } from './crypto/pairing';
import { relayBaseUrl, relayRoomUrl, validateBridgeUrl, defaultBridgeUrl } from './protocol/url';
import { ed25519 } from '@noble/curves/ed25519';
import { randomBytes, hex, unhex } from './crypto/primitives';
import { storageGet, storageSet } from './storage';
import { decryptKey, encryptKey, newSalt } from './passcode';
import { lockState } from './lockout';
import { idleExpired } from './idle';

interface Conn {
  client: BridgeClient;
  socket: WebSocket;
  pingTimer: ReturnType<typeof setInterval> | null;
  url: string;
}

let conn: Conn | null = null;
const passcodeLock = lockState();
let sessionKey: Uint8Array | null = null;
let connecting: Promise<Conn> | null = null;
let lastUse = Date.now();

function browserName(): string {
  return typeof navigator !== 'undefined' && /firefox/i.test(navigator.userAgent) ? 'firefox' : 'chrome';
}

async function identity(): Promise<{ priv: Uint8Array; created: boolean }> {
  const stored = await storageGet(['identityPriv', 'passcodeProtected', 'passcodeSalt', 'encryptedIdentity']);
  if (stored.passcodeProtected) {
    if (!sessionKey && typeof chrome.storage.session !== 'undefined') {
      const session = await chrome.storage.session.get(['identityKey']);
      if (typeof session.identityKey === 'string') sessionKey = unhex(session.identityKey);
    }
    if (!sessionKey) throw new BridgeError('passcode locked', 'connect');
    return { priv: sessionKey, created: false };
  }
  if (stored.identityPriv) return { priv: unhex(stored.identityPriv), created: false };
  const priv = randomBytes(32);
  await storageSet({ identityPriv: hex(priv) });
  return { priv, created: true };
}

async function connect(): Promise<Conn> {
  lastUse = Date.now();
  if (conn) return conn;
  if (connecting) return connecting;
  connecting = (async () => {
    const stored = await storageGet(['pinnedAppPub', 'bridgeUrl', 'beaconRoom']);
    if (!stored.pinnedAppPub) throw new BridgeError('not paired', 'connect');
    const { priv } = await identity();
    let url = stored.bridgeUrl || defaultBridgeUrl;
    if (/^wss:/.test(url) && stored.beaconRoom) {
      url = relayRoomUrl(relayBaseUrl(url), stored.beaconRoom);
    }
    const socket = new WebSocket(url);
    socket.binaryType = 'arraybuffer';
    await new Promise<void>((resolve, reject) => {
      const timer = setTimeout(() => {
        try { socket.close(); } catch { /* closed */ }
        reject(new BridgeError('connect timeout', 'connect'));
      }, 8000);
      socket.addEventListener('open', () => { clearTimeout(timer); resolve(); });
      socket.addEventListener('error', () => { clearTimeout(timer); reject(new BridgeError('cannot reach the app', 'connect')); });
    });
    const pipe = pipeFromWebSocket(socket as never);
    const { client } = await BridgeClient.connect(pipe, {
      identityPriv: priv,
      pinnedAppPub: unhex(stored.pinnedAppPub),
      browser: browserName(),
      name: `${browserName()} extension`,
    });
    const pingTimer = setInterval(() => {
      if (idleExpired(lastUse, Date.now())) {
        drop();
        return;
      }
      void client.ping().catch(() => drop());
    }, 25000);
    const next: Conn = { client, socket, pingTimer, url };
    conn = next;
    socket.addEventListener('close', () => {
      if (conn === next) drop();
    });
    return next;
  })();
  try {
    return await connecting;
  } finally {
    connecting = null;
  }
}

function drop() {
  if (!conn) return;
  const old = conn;
  conn = null;
  if (old.pingTimer) clearInterval(old.pingTimer);
  try { old.client.close(); } catch { /* closed */ }
  try { old.socket.close(); } catch { /* closed */ }
}

function originFromTab(tab?: chrome.tabs.Tab): string | null {
  const raw = tab?.url;
  if (!raw) return null;
  try {
    const url = new URL(raw);
    if (url.protocol !== 'https:' && url.protocol !== 'http:') return null;
    return url.origin;
  } catch {
    return null;
  }
}

async function activeTab(): Promise<chrome.tabs.Tab | undefined> {
  const tabs = await chrome.tabs.query({ active: true, currentWindow: true });
  return tabs[0];
}

async function status() {
  const stored = await storageGet(['pinnedAppPub']);
  if (!stored.pinnedAppPub) return { status: 'unpaired' };
  if (!conn) {
    try {
      await connect();
    } catch {
      return { status: 'disconnected' };
    }
  }
  if (!conn) return { status: 'disconnected' };
  return { status: conn.client.hello.state === 'unlocked' ? 'ready' : 'locked', comfort: conn.client.hello.comfort };
}

async function fillTab(tabId: number, code: string): Promise<{ filled: boolean; count: number }> {
  await chrome.scripting.executeScript({ target: { tabId }, files: ['content/fill.js'] });
  return chrome.tabs.sendMessage(tabId, { t: 'sigilbox-fill', code });
}

async function handleFill(tab: chrome.tabs.Tab | undefined, accountId?: string) {
  const origin = originFromTab(tab);
  if (!origin || !tab?.id) return { error: 'noOrigin' };
  const connection = await connect();
  const found = await connection.client.find(origin);
  const linked = found.items.filter((item) => item.linked);
  const target = accountId
    ? found.items.find((item) => item.id === accountId)
    : linked[0] ?? found.items[0];
  if (!target) return { error: 'noMatch' };
  try {
    const answer = await connection.client.code(target.id, origin);
    const result = await fillTab(tab.id, answer.code);
    return { ...result, validFor: answer.validFor };
  } catch (error) {
    if (error instanceof BridgeError && error.kind === 'denied') return { error: 'denied', reason: error.reason };
    throw error;
  }
}

async function handlePair(wordsJoined: string, address?: string): Promise<{ confirmation?: string | null; error?: string }> {
  let secret: Uint8Array;
  try {
    secret = decodePairingWords(wordsJoined.trim().toLowerCase().split(/[-\s]+/));
  } catch {
    return { error: 'badWords' };
  }
  const psk = pairingPsk(secret);
  const { priv } = await identity();
  const stored = await storageGet(['bridgeUrl']);
  let url = stored.bridgeUrl || defaultBridgeUrl;
  if (address) {
    url = /^wss?:\/\//.test(address) ? address : `ws://${address}`;
  } else if (/^wss:/.test(url)) {
    url = relayRoomUrl(relayBaseUrl(url), bridgeRoomId(psk));
  }
  const socket = new WebSocket(url);
  socket.binaryType = 'arraybuffer';
  try {
    await new Promise<void>((resolve, reject) => {
      const timer = setTimeout(() => {
        try { socket.close(); } catch { /* closed */ }
        reject(new Error('timeout'));
      }, 8000);
      socket.addEventListener('open', () => { clearTimeout(timer); resolve(); });
      socket.addEventListener('error', () => { clearTimeout(timer); reject(new Error('connect')); });
    });
    const pipe = pipeFromWebSocket(socket as never);
    const { client, confirmation, peerPub } = await BridgeClient.connect(pipe, {
      identityPriv: priv,
      psk,
      browser: browserName(),
      name: `${browserName()} extension`,
    });
    client.close();
    const beacon = peerBeaconKey(psk, ed25519.getPublicKey(priv), peerPub);
    await storageSet({ pinnedAppPub: hex(peerPub), beaconRoom: bridgeRoomId(beacon) });
    return { confirmation };
  } catch {
    try { socket.close(); } catch { /* ignore */ }
    return { error: 'pairingFailed' };
  }
}

const suggestScriptId = 'sigilbox-suggest';

async function updateSuggestRegistration(enabled: boolean): Promise<void> {
  if (!chrome.scripting?.registerContentScripts) return;
  try {
    const existing = await chrome.scripting.getRegisteredContentScripts({ ids: [suggestScriptId] });
    if (existing.length > 0) {
      await chrome.scripting.unregisterContentScripts({ ids: [suggestScriptId] });
    }
    if (enabled) {
      await chrome.scripting.registerContentScripts([
        {
          id: suggestScriptId,
          js: ['content/suggest.js'],
          matches: ['<all_urls>'],
          runAt: 'document_idle',
        },
      ]);
    }
  } catch {
    await storageSet({ suggestOnLoad: false });
  }
}

void (async () => {
  const stored = await storageGet(['suggestOnLoad']);
  if (stored.suggestOnLoad === true) await updateSuggestRegistration(true);
})();

chrome.runtime.onMessage.addListener((message, sender, sendResponse) => {
  const respond = (promise: Promise<unknown>) => {
    promise.then(sendResponse, (error) => sendResponse({ error: 'internal', detail: String(error?.message ?? error) }));
    return true;
  };
  switch (message?.t) {
    case 'get-status':
      return respond(status());
    case 'find': {
      return respond((async () => {
        const tab = await activeTab();
        const origin = originFromTab(tab);
        if (!origin) return { error: 'noOrigin' };
        const connection = await connect();
        try {
          const found = await connection.client.find(origin);
          return { origin, ...found, state: connection.client.hello.state };
        } catch (error) {
          if (error instanceof BridgeError && error.kind === 'denied') return { error: 'denied', reason: error.reason, origin };
          throw error;
        }
      })());
    }
    case 'fill':
      return respond((async () => handleFill(await activeTab(), message.accountId))());
    case 'copy-code': {
      return respond((async () => {
        const tab = await activeTab();
        const origin = originFromTab(tab);
        if (!origin) return { error: 'noOrigin' };
        const connection = await connect();
        try {
          return await connection.client.code(message.accountId, origin);
        } catch (error) {
          if (error instanceof BridgeError && error.kind === 'denied') return { error: 'denied', reason: error.reason };
          throw error;
        }
      })());
    }
    case 'link':
      return respond((async () => {
        const tab = await activeTab();
        const origin = originFromTab(tab);
        if (!origin) return { error: 'noOrigin' };
        const connection = await connect();
        try {
          const account = await connection.client.link(origin, message.accountId);
          return { account };
        } catch (error) {
          if (error instanceof BridgeError && error.kind === 'denied') return { error: 'denied', reason: error.reason };
          throw error;
        }
      })());
    case 'pair':
      return respond(handlePair(message.words ?? '', typeof message.address === 'string' ? message.address : undefined));
    case 'forget':
      return respond((async () => {
        drop();
        await chrome.storage.local.remove(['pinnedAppPub', 'beaconRoom']);
        return { ok: true };
      })());
    case 'set-settings':
      return respond((async () => {
        if (typeof message.bridgeUrl === 'string') {
          validateBridgeUrl(message.bridgeUrl);
          await storageSet({ bridgeUrl: message.bridgeUrl });
          drop();
        }
        if (typeof message.suggestOnLoad === 'boolean') {
          await storageSet({ suggestOnLoad: message.suggestOnLoad });
          await updateSuggestRegistration(message.suggestOnLoad);
        }
        return { ok: true };
      })());
    case 'passcode-protect':
      return respond((async () => {
        const stored = await storageGet(['identityPriv', 'passcodeProtected']);
        if (stored.passcodeProtected) return { error: 'already' };
        const passcode = typeof message.passcode === 'string' ? message.passcode : '';
        if (passcode.length < 8) return { error: 'tooShort' };
        let key: Uint8Array;
        if (stored.identityPriv) key = unhex(stored.identityPriv);
        else { key = randomBytes(32); }
        const salt = newSalt();
        const blob = await encryptKey(passcode, salt, key);
        await storageSet({ passcodeProtected: true, passcodeSalt: salt, encryptedIdentity: blob });
        await chrome.storage.local.remove(['identityPriv']);
        sessionKey = key;
        if (typeof chrome.storage.session !== 'undefined') {
          await chrome.storage.session.set({ identityKey: hex(key) });
        }
        return { ok: true };
      })());
    case 'passcode-unprotect':
      return respond((async () => {
        const stored = await storageGet(['passcodeSalt', 'encryptedIdentity', 'passcodeProtected']);
        if (!stored.passcodeProtected || !stored.passcodeSalt || !stored.encryptedIdentity) return { error: 'notProtected' };
        const key = await decryptKey(typeof message.passcode === 'string' ? message.passcode : '', stored.passcodeSalt, stored.encryptedIdentity);
        if (!key) return { error: 'wrongPasscode' };
        await storageSet({ identityPriv: hex(key) });
        await chrome.storage.local.remove(['passcodeProtected', 'passcodeSalt', 'encryptedIdentity']);
        sessionKey = key;
        return { ok: true };
      })());
    case 'passcode-status':
      return respond((async () => {
        const stored = await storageGet(['passcodeProtected']);
        return { protected: stored.passcodeProtected === true, unlocked: sessionKey !== null || stored.passcodeProtected !== true, lockedOut: passcodeLock.locked(), lockoutMs: passcodeLock.remainingMs() };
      })());
    case 'passcode-unlock':
      return respond((async () => {
        if (passcodeLock.locked()) return { error: 'lockedOut', ms: passcodeLock.remainingMs() };
        const stored = await storageGet(['passcodeSalt', 'encryptedIdentity']);
        if (!stored.passcodeSalt || !stored.encryptedIdentity) return { error: 'notProtected' };
        const key = await decryptKey(message.passcode ?? '', stored.passcodeSalt, stored.encryptedIdentity);
        if (!key) {
          passcodeLock.failure();
          return { error: passcodeLock.locked() ? 'lockedOut' : 'wrongPasscode', ms: passcodeLock.remainingMs() };
        }
        passcodeLock.success();
        sessionKey = key;
        if (typeof chrome.storage.session !== 'undefined') {
          await chrome.storage.session.set({ identityKey: hex(key) });
        }
        return { ok: true };
      })());
    case 'passcode-lock':
      return respond((async () => {
        sessionKey = null;
        if (typeof chrome.storage.session !== 'undefined') await chrome.storage.session.remove(['identityKey']);
        drop();
        return { ok: true };
      })());
    case 'get-settings':
      return respond((async () => {
        const stored = await storageGet(['bridgeUrl', 'suggestOnLoad', 'pinnedAppPub']);
        return {
          bridgeUrl: stored.bridgeUrl || defaultBridgeUrl,
          suggestOnLoad: stored.suggestOnLoad === true,
          paired: !!stored.pinnedAppPub,
        };
      })());
    case 'sigilbox-suggest-fill':
      return respond((async () => handleFill(sender.tab))());
    default:
      return undefined;
  }
});

chrome.commands?.onCommand.addListener((command) => {
  if (command !== 'fill-code') return;
  void (async () => {
    const tab = await activeTab();
    await handleFill(tab);
  })();
});

export {};
