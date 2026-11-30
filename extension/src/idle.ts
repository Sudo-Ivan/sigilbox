// The extension keeps its connection to the app only while it is being used.
// A quiet connection is closed so the browser can stop the background worker
// and neither side keeps waking up for keepalive pings.
export const connectionIdleMs = 2 * 60 * 1000;

export function idleExpired(lastUse: number, now: number, limit = connectionIdleMs): boolean {
  return now - lastUse >= limit;
}
