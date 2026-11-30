// Runtime validation for the bridge application messages. Hand-written on
// purpose: the extension ships no validation framework.

export type DeniedReason =
  | 'locked'
  | 'noMatch'
  | 'notLinked'
  | 'rateLimited'
  | 'rejected'
  | 'unknownAccount'
  | 'badRequest';

const wireReasons: Record<string, DeniedReason> = {
  locked: 'locked',
  unlinked: 'notLinked',
  rate: 'rateLimited',
  declined: 'rejected',
  inactive: 'rejected',
  unsupported: 'badRequest',
};

export interface Candidate {
  id: string;
  issuer: string;
  name: string;
  linked: boolean;
}

export type BridgeMessage =
  | { t: 'hello'; ver: number; state?: string; comfort?: string }
  | { t: 'find'; origin: string }
  | { t: 'candidates'; items: Candidate[]; canLink?: boolean }
  | { t: 'code'; id?: string; origin?: string; code?: string; validFor?: number }
  | { t: 'link'; origin: string; account?: string }
  | { t: 'linked'; account: string }
  | { t: 'denied'; reason: DeniedReason }
  | { t: 'ping' }
  | { t: 'pong' }
  | { t: 'error'; message: string };

const MAX_MESSAGE = 64 * 1024;

function str(value: unknown, max = 512): string | null {
  if (typeof value !== 'string' || value.length > max) return null;
  return value;
}

export function parseMessage(raw: Uint8Array): BridgeMessage | null {
  if (raw.length > MAX_MESSAGE) return null;
  let data: unknown;
  try {
    data = JSON.parse(new TextDecoder().decode(raw));
  } catch {
    return null;
  }
  if (typeof data !== 'object' || data === null) return null;
  const obj = data as Record<string, unknown>;
  const t = str(obj.t, 32);
  switch (t) {
    case 'hello':
      if (typeof obj.ver !== 'number') return null;
      return { t: 'hello', ver: obj.ver, state: str(obj.state) ?? undefined, comfort: str(obj.comfort) ?? undefined };
    case 'find': {
      const origin = str(obj.origin, 512);
      if (!origin) return null;
      return { t: 'find', origin };
    }
    case 'candidates': {
      if (!Array.isArray(obj.items) || obj.items.length > 100) return null;
      const items: Candidate[] = [];
      for (const item of obj.items) {
        if (typeof item !== 'object' || item === null) return null;
        const it = item as Record<string, unknown>;
        const id = str(it.id, 64);
        const issuer = str(it.issuer, 128);
        const name = str(it.name, 128);
        if (!id || issuer === null || name === null) return null;
        items.push({ id, issuer, name, linked: it.linked === true });
      }
      return { t: 'candidates', items, canLink: obj.canLink === true };
    }
    case 'code': {
      const code = obj.code === undefined ? undefined : str(obj.code, 16);
      if (obj.code !== undefined && !code) return null;
      return {
        t: 'code',
        id: str(obj.id, 64) ?? undefined,
        origin: str(obj.origin) ?? undefined,
        code: code ?? undefined,
        validFor: typeof obj.validFor === 'number' ? obj.validFor : undefined,
      };
    }
    case 'link': {
      const origin = str(obj.origin);
      if (!origin) return null;
      return { t: 'link', origin, account: str(obj.account, 64) ?? undefined };
    }
    case 'linked': {
      const account = str(obj.account, 64);
      if (!account) return null;
      return { t: 'linked', account };
    }
    case 'denied': {
      const wire = str(obj.reason, 32);
      const reason = wire ? wireReasons[wire] : null;
      if (!reason) return null;
      return { t: 'denied', reason };
    }
    case 'ping':
      return { t: 'ping' };
    case 'pong':
      return { t: 'pong' };
    case 'error': {
      const message = str(obj.message, 256);
      if (!message) return null;
      return { t: 'error', message };
    }
    default:
      return null;
  }
}

export function encodeMessage(message: object): Uint8Array {
  const out = new TextEncoder().encode(JSON.stringify(message));
  if (out.length > MAX_MESSAGE) throw new Error('message too large');
  return out;
}
