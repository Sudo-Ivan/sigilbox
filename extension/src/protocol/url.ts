// Bridge and relay URL validation per the spec: ws only for loopback or
// private hosts, wss everywhere else, no credentials, relay rooms live at
// /r/<32 hex>.

export class UrlError extends Error {}

function isPrivateHost(host: string): boolean {
  const h = host.toLowerCase();
  if (h === 'localhost' || h.endsWith('.localhost')) return true;
  if (h === '[::1]' || h === '::1') return true;
  const bare = h.startsWith('[') && h.endsWith(']') ? h.slice(1, -1) : h;
  if (bare === '::1') return true;
  if (/^fc/.test(bare) || /^fd/.test(bare) || /^fe80/.test(bare)) {
    if (bare.includes(':')) return true;
  }
  const v4 = /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/.exec(bare);
  if (v4) {
    const a = parseInt(v4[1]!, 10);
    const b = parseInt(v4[2]!, 10);
    if (a === 127 || a === 10 || a === 0) return true;
    if (a === 192 && b === 168) return true;
    if (a === 172 && b >= 16 && b <= 31) return true;
    if (a === 169 && b === 254) return true;
    return false;
  }
  return false;
}

export function isPrivateOrLoopback(host: string): boolean {
  return isPrivateHost(host);
}

export function validateBridgeUrl(raw: string): string {
  let url: URL;
  try {
    url = new URL(raw);
  } catch {
    throw new UrlError('That is not a valid address.');
  }
  if (url.protocol !== 'ws:' && url.protocol !== 'wss:') {
    throw new UrlError('The address must start with ws:// or wss://.');
  }
  if (url.username || url.password) {
    throw new UrlError('The address must not contain a user name or password.');
  }
  const hostOnly = url.hostname;
  if (url.protocol === 'ws:' && !isPrivateHost(hostOnly)) {
    throw new UrlError('Plain ws:// only works for addresses on this machine or the local network.');
  }
  const port = url.port ? parseInt(url.port, 10) : url.protocol === 'wss:' ? 443 : 80;
  if (port < 1 || port > 65535) throw new UrlError('Bad port.');
  if (url.pathname !== '/' && url.pathname !== '') {
    throw new UrlError('The address must not contain a path.');
  }
  if (url.search || url.hash) throw new UrlError('The address must not contain parameters.');
  return url.toString().replace(/\/$/, '');
}


export function relayBaseUrl(raw: string): string {
  const url = new URL(raw);
  if (/^\/r\/[0-9a-f]{32}$/.test(url.pathname)) {
    url.pathname = '/';
  }
  return url.toString().replace(/\/$/, '');
}

export function relayRoomUrl(relayBase: string, roomId: string): string {
  if (!/^[0-9a-f]{32}$/.test(roomId)) throw new UrlError('bad room id');
  const base = relayBase.endsWith('/') ? relayBase.slice(0, -1) : relayBase;
  return `${base}/r/${roomId}`;
}

export const defaultBridgeUrl = 'ws://127.0.0.1:47892';
