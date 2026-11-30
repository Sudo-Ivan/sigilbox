# Sync

Sync copies the whole vault between your own devices over the local network. It is off by default. The reference implementation is `lib/sync/sync_channel.dart` for the wire protocol and `lib/sync/sync_merge.dart` for the merge rules.

## What is shared

Everything. Sync copies the entire vault payload, including Steam shared secrets, identity secrets, and session tokens. There is no selective sync. Only pair devices you control.

## Pairing

Pairing happens once per pair of devices. One device shows six words and a QR code. The other scans the QR or types the words. The words encode a one time secret that is mixed into the key derivation, so a network attacker who does not know the words cannot complete the handshake. A pairing session accepts exactly one attempt and the code expires after two minutes.

Both screens then show a four digit number derived from the handshake. The numbers match only if both sides share the same keys. Compare them before confirming. This is the check that catches a man in the middle who somehow learned the words.

After pairing, each device pins the other's Ed25519 identity key and only accepts that key.

## The handshake

Each side generates a fresh ephemeral X25519 key and a 16 byte nonce. The initiator's first frame is one type byte, its ephemeral public key, and its nonce. The responder answers with its ephemeral key and nonce. Both sides derive the shared secret, reject an all-zero result, and hash a transcript of the label, both ephemeral keys, and both nonces.

Session keys come from HKDF-SHA256 over the shared secret. The salt is the transcript hash, or the transcript hash concatenated with the pairing secret during pairing. Separate keys are derived for each direction with the info strings `sigilbox-sync-v1|i2r` and `sigilbox-sync-v1|r2i`. During pairing a separate key derives the four digit confirmation number.

Each side then proves its identity with an Ed25519 signature over the transcript, sent inside the encrypted channel. During pairing an HMAC over the transcript with the pairing secret is appended. Without pairing, the pinned identity key is checked instead.

Data frames are AES-256-GCM with a counter nonce per direction and the frame length plus direction string as authenticated data. Frames are length prefixed, at most 4 MiB. The channel closes after 30 seconds idle or 2 minutes total.

## Merge rules

The newest edit wins, by the `modified` timestamp on each account. Ties break toward the canonically smaller account encoding so both sides converge. Timestamps more than 24 hours in the future are clamped to now, so a wrong clock cannot dominate the merge forever.

- Tombstones record deletions with their timestamps. A deletion applies when the tombstone is newer than the account's last edit, so editing an account on one device and deleting it on another resolves by time
- HOTP counters take the maximum of both sides, never the winner's value alone, so a counter never moves backward
- The local sort order is kept for accounts that exist locally. New remote accounts append at the end
- Large deletion guard: if a merge would remove more than 30 percent of the local accounts, with a floor of 5, the merge pauses and asks before applying

## Discovery

Paired devices find each other with a UDP broadcast on port 47891. The broadcast carries a short keyed tag derived per peer, so only paired devices can match it. Other devices on the network learn nothing from it, not even that a Sigilbox instance exists.

## Network allow list

Auto sync only runs on networks you mark as trusted, and never on mobile data or a VPN. Android cannot read the wifi name without the location permission, so instead of the SSID the app remembers a fingerprint of the network (derived from network state) and matches on that. No location permission is requested.

Sync only runs while the app is open and unlocked on both devices. It is not available in the browser build.

## Error states

The sync screen shows one of these per peer or per attempt, mapped from `SyncError` in `lib/sync/sync_model.dart`:

- `notEnabled`, `locked`: sync is off or the vault is locked. Unlock first
- `noNetwork`: no usable network at all
- `networkNotAllowed`: you are on a network that is not in the trusted list. Trust it or start a manual sync
- `peerNotFound`, `peerUnreachable`: the other device is not answering. Both devices must be on the same network with the app open
- `authFailed`: the pinned key did not match. If you reinstalled the app on one device, remove the peer and pair again
- `versionMismatch`: the two app versions do not speak the same protocol. Update both
- `timeout`, `pairingExpired`: the attempt ran out of time. Pairing codes expire after two minutes
- `tooLarge`: the vault frame exceeded the 4 MiB limit
- `mergeNeedsConfirm`: the large deletion guard fired. Confirm or cancel on screen
- `pairingFailed`: the words were wrong or the session broke. Start pairing again
- `cancelled`, `internal`: the operation was cancelled or hit an unexpected error
