# Threat model

## Assets

- Account secrets (TOTP and HOTP seeds). Losing them to an attacker means every account they protect is one password away from takeover
- Steam shared secrets, identity secrets, and session tokens. These move trades and items
- The vault passphrases, including the duress PIN
- The list of accounts itself, which reveals what services you use
- Device pairing keys for sync and bridge

## Adversaries and what covers them

### A lost or stolen locked device

The vault file is AES-256-GCM ciphertext. With a passphrase set, the data key only exists wrapped under Argon2id. Without a passphrase, the raw data key sits in the operating system secure store, which is why the app steers you toward a passphrase.

Limits: a short PIN can be brute forced offline from a copied vault file. Argon2id with 64 MiB of memory and 3 iterations slows each guess to a fraction of a second on one core, but a 6 digit PIN has only a million combinations. The app warns about this when you pick a PIN. A password or a hardware key is the stronger choice.

On Android, biometric unlock is bound to the Keystore: the vault key copy is wrapped by a key that only works inside a successful biometric prompt, is invalidated when enrolled biometrics change, and uses StrongBox when the device has one. On other platforms biometric unlock stores the data key in the operating system secure store, protected only as much as that store is.

### A copied vault file or backup

Same protection as the locked device, minus the secure store. The passphrase is the whole defense. Since format version 2 the header is authenticated, so an attacker cannot weaken the Argon2 parameters or strip the hardware factor by editing the file. See [vault-format.md](vault-format.md).

### Malware running as the same user

This is the hardest case and the honest answer is: partly covered.

On Linux the process locks itself down before the interface starts. It sets no_new_privs, marks itself non-dumpable so same-user processes cannot read its memory through ptrace, disables core dumps, and then drops filesystem access with Landlock outside a small allow list: its own bundle, system libraries, device nodes, its data directory, desktop runtime sockets, and the folders you pick for import and export. SSH keys, browser profiles, and other applications' data in your home directory are unreadable even if the app itself is compromised. Landlock cannot restrict network access, so sync traffic is not covered by it. `SIGILBOX_NO_SANDBOX=1` turns off only the Landlock part. Inside Flatpak the step is skipped because Flatpak already confines the app.

On other platforms there is no equivalent. Malware running as your user on Windows or macOS can read what the app reads while it is unlocked.

### A hostile peer on the local network (sync)

Sync is end to end encrypted with ephemeral X25519 and authenticated with pinned Ed25519 identity keys after pairing. A network attacker who cannot pair sees only ciphertext. Pairing itself uses a one time code mixed into the key derivation and a four digit confirmation number you compare on both screens, so a man in the middle during pairing produces different numbers. Details in [sync.md](sync.md).

Limits: the confirmation number is 4 digits. You have to actually compare it.

### A hostile website (bridge)

The extension fills codes only for accounts you linked to that exact domain. Host matching is exact or subdomain, never parent domain, and internationalized domain names are compared in punycode form with a warning when non-ASCII characters are involved. Plain HTTP is only accepted for localhost. HOTP fills always ask, because filling a counter code burns it. Rate limiting caps requests per paired browser, 5 per minute by default. Details in [bridge.md](bridge.md).

Limits: comfort level `unlocked` fills without a per-fill prompt. A malicious script on a legitimate linked domain can still read the code after it is filled, same as if you typed it.

### A hostile import file

Import files are parsed with bounds: at most 2000 accounts, QR images at most 20 MiB, digit counts, periods, and field sizes are clamped, and hostile Argon2 parameters in encrypted backups (memory, salt, and key sizes outside accepted ranges) are rejected rather than executed.

### A hostile backup folder

Automatic backups are copies of the encrypted vault container. A network drive or synced folder that can read them gets ciphertext. One that can write them can replace a backup with garbage, which you notice at restore time, or with an older copy of your own backup.

Limits: there is no integrity chain across backups. Keep at least one backup somewhere you control.

### A compromised relay

The relay is a blind pipe. It sees ciphertext, message sizes, timing, and room ids, never plaintext, because the bridge handshake keys never pass through it in the clear. A hostile relay can drop or delay messages and can refuse rooms. It cannot read codes and cannot pair with your app. Self hosting removes the trust question entirely, see [bridge.md](bridge.md).

## What the platform layers add on Android

FLAG_SECURE is on by default, so the screen is excluded from screenshots and the recents thumbnail. Taps are dropped while another window sits on top (tapjacking), overlay windows are hidden on Android 12 and newer, and autofill is disabled. Release builds ship through R8 with obfuscation and stripped log calls.

Limits: these measures stop casual capture and the common overlay attacks. They do nothing against a compromised operating system.

## Clipboard

Copied codes are marked sensitive so Android does not show them in the clipboard preview. The clipboard can clear itself after 15 or 30 seconds or a longer delay, configurable in Settings, and the clear only fires if the clipboard still holds the code, so it never deletes something else you copied.

Limits: the clearing is best effort. It reads the clipboard back before erasing, but a platform that denies clipboard reads (or a race with another copy) can leave the code in place. Any app that can read the clipboard while the code sits in it can read the code.

## Duress PIN limits

The duress PIN never unlocks the vault. It opens a fake calculator or calendar, and if wipe is on it deletes the local vault file. The disguise is for a casual look at the home screen. The Android package name still says Sigilbox in system settings, and a determined examiner with the vault file can see that a duress record exists in the header.

## Assumptions

- The device is not rooted and the operating system is not compromised
- The user compares the pairing confirmation digits and the pairing words come from a screen they trust
- The user picks a passphrase stronger than a short PIN for a vault that matters, or enrolls a hardware key
- Steam's servers are what they are. Enrollment, confirmations, and QR sign-in talk to Steam directly
