// Persistent state in storage.local, plus the optional passcode protection.
// The identity key and the pinned app key are not secrets in the web-of-trust
// sense (they authenticate this browser), but the passcode option encrypts
// them at rest for shared machines.

export interface StoredState {
  identityPriv?: string;
  pinnedAppPub?: string;
  bridgeUrl?: string;
  suggestOnLoad?: boolean;
  passcodeProtected?: boolean;
  passcodeSalt?: string;
  beaconRoom?: string;
  encryptedIdentity?: string;
}

export async function storageGet(keys: (keyof StoredState)[]): Promise<StoredState> {
  return (await (chrome.storage.local.get as (k: string[]) => Promise<Record<string, unknown>>)(keys as string[])) as StoredState;
}

export function storageSet(values: Partial<StoredState>): Promise<void> {
  return chrome.storage.local.set(values);
}
