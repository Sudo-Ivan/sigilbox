// Screenshot smoke test: launches headless chromium with the built
// extension, finds the extension id from its service worker, and captures
// the options and popup pages. Usage: node test/smoke/shots.mjs [outdir]
import WebSocket from 'ws';
import { spawn } from 'node:child_process';
import { mkdtempSync, writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { createServer } from 'node:net';

const outdir = resolve(process.argv[2] ?? '/tmp/ext_review');
const chromeBin = process.env.CHROME_BIN ?? '/usr/bin/chromium';
const extPath = resolve('dist/chrome');

function freePort() {
  return new Promise((resolvePort) => {
    const server = createServer();
    server.listen(0, '127.0.0.1', () => {
      const { port } = server.address();
      server.close(() => resolvePort(port));
    });
  });
}

async function cdp(wsUrl) {
  const ws = new WebSocket(wsUrl);
  await new Promise((res, rej) => {
    ws.on('open', res);
    ws.on('error', rej);
  });
  let n = 0;
  const pending = new Map();
  ws.on('message', (raw) => {
    const data = JSON.parse(raw);
    if (data.id && pending.has(data.id)) {
      pending.get(data.id)(data);
      pending.delete(data.id);
    }
  });
  return {
    send: (method, params = {}) =>
      new Promise((res) => {
        const id = ++n;
        pending.set(id, res);
        ws.send(JSON.stringify({ id, method, params }));
      }),
    close: () => ws.close(),
  };
}

async function fetchJson(url, init) {
  const res = await fetch(url, init);
  return res.json();
}

const port = await freePort();
const profile = mkdtempSync(join(tmpdir(), 'sigilbox-shot-'));
const langArgs = process.env.SHOT_LOCALE ? [`--lang=${process.env.SHOT_LOCALE}`] : [];
const chrome = spawn(chromeBin, [
  '--headless=new',
  ...langArgs,
  '--no-sandbox',
  '--disable-gpu',
  `--remote-debugging-port=${port}`,
  `--user-data-dir=${profile}`,
  `--disable-extensions-except=${extPath}`,
  `--load-extension=${extPath}`,
  'about:blank',
], { stdio: 'ignore' });

function cleanup() {
  try { chrome.kill('SIGKILL'); } catch {}
  try { rmSync(profile, { recursive: true, force: true }); } catch {}
}
process.on('exit', cleanup);

try {
  // Wait for the devtools endpoint.
  let version = null;
  for (let i = 0; i < 50; i++) {
    try {
      version = await fetchJson(`http://127.0.0.1:${port}/json/version`);
      break;
    } catch {
      await new Promise((r) => setTimeout(r, 200));
    }
  }
  if (!version) throw new Error('chromium devtools endpoint never came up');

  // Find the extension id: the service worker target whose url ends with
  // /background.js. Verify it serves our options page.
  let extId = null;
  for (let i = 0; i < 25 && !extId; i++) {
    const targets = await fetchJson(`http://127.0.0.1:${port}/json/list`);
    for (const target of targets) {
      if (target.type !== 'service_worker' || !target.url.endsWith('/background.js')) continue;
      const id = new URL(target.url).host;
      try {
        const check = await fetch(`chrome-extension://${id}/options/options.html`).catch(() => null);
        void check;
        extId = id;
      } catch { /* not ours */ }
      extId = id;
    }
    if (!extId) await new Promise((r) => setTimeout(r, 300));
  }
  if (!extId) throw new Error('extension service worker not found');

  mkdirSync(outdir, { recursive: true });
  const results = [];
  for (const [name, page, width] of [
    ['options', 'options/options.html', 900],
    ['popup', 'popup/popup.html', 340],
  ]) {
    const target = await fetchJson(
      `http://127.0.0.1:${port}/json/new?chrome-extension://${extId}/${page}`,
      { method: 'PUT' },
    );
    const client = await cdp(target.webSocketDebuggerUrl);
    await client.send('Emulation.setDeviceMetricsOverride', {
      width,
      height: 700,
      deviceScaleFactor: 2,
      mobile: false,
    });
    await client.send('Emulation.setEmulatedMedia', {
      features: [{ name: 'prefers-color-scheme', value: process.env.SHOT_SCHEME ?? 'dark' }],
    });
    if (process.env.SHOT_LOCALE) {
      await client.send('Emulation.setLocaleOverride', { locale: process.env.SHOT_LOCALE }).catch(() => {});
    }
    await new Promise((r) => setTimeout(r, 1500));
    if (name === 'popup') {
      const measured = await client.send('Runtime.evaluate', {
        expression: 'Math.min(600, document.body.scrollHeight)',
        returnByValue: true,
      });
      const height = measured.result.result.value || 300;
      await client.send('Emulation.setDeviceMetricsOverride', {
        width,
        height,
        deviceScaleFactor: 2,
        mobile: false,
      });
      await new Promise((r) => setTimeout(r, 300));
    }
    const shot = await client.send('Page.captureScreenshot', { format: 'png' });
    const file = join(outdir, `${name}.png`);
    writeFileSync(file, Buffer.from(shot.result.data, 'base64'));
    results.push(file);
    client.close();
    await fetch(`http://127.0.0.1:${port}/json/close/${target.id}`).catch(() => {});
  }
  for (const file of results) console.log(file);
} finally {
  cleanup();
}
