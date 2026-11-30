// Small lockout counter for passcode attempts. The background script keeps
// the instance in memory and mirrors the deadline into storage.session.
export interface LockState {
  failure(): void;
  success(): void;
  locked(): boolean;
  remainingMs(): number;
}

export function lockState(limit = 5, durationMs = 30000): LockState {
  let failures = 0;
  let until = 0;
  return {
    failure() {
      failures++;
      if (failures >= limit) {
        until = Date.now() + durationMs;
        failures = 0;
      }
    },
    success() {
      failures = 0;
      until = 0;
    },
    locked() {
      return Date.now() < until;
    },
    remainingMs() {
      return Math.max(0, until - Date.now());
    },
  };
}
