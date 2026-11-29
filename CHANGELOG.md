# Changelog

## 0.2.1

- The browser build shows live codes again. A 64 bit counter operation that web builds cannot run made every code fall back to dashes
- The README shows two screenshots of the app
- flutter_secure_storage moves to version 11. That release drops the automatic migration of keys written before version 10, so if you are upgrading from before 0.2.0, install 0.2.0 first and open the app once, or keep a backup file ready. Without that, a vault with no passphrase or a biometric key asks you to import a backup
- The vault file format is now version 2. The header is authenticated, so editing the Argon2 parameters, the purpose, the hardware slot, or the version number makes the file fail to open. Vaults upgrade themselves after the next unlock, backups write in the new format, and imports still read the old one
- New vaults and backups use stronger Argon2id defaults, 64 MiB of memory and 3 iterations. Existing vaults keep the parameters they were created with
- New PINs need 6 to 12 digits, up from 4. Shorter PINs on existing vaults still unlock. When you pick a PIN the app now warns that a copied vault file can be guessed quickly, and that a password or hardware key is stronger
- Vault writes replace the file more carefully. The old copy is kept as a backup during the write and restored automatically if the vault file ever goes missing

## 0.2.0

- Account icons use the Simple Icons logo pack, searchable in the picker. Brands the pack no longer carries keep the letter mark
- Device to device sync over the local network, off by default. Pairing uses six words or a QR and a four digit confirmation. The vault stays encrypted end to end, sync only runs while both devices are open and unlocked, and never on cellular or a VPN. Auto sync is limited to networks you trust, remembered by a network fingerprint instead of the wifi name so no location permission is needed. Large deletions ask before they apply
- Imported backup files are checked before use. Hostile Argon2 parameters, bad salt or key sizes, and malformed hardware records are rejected instead of crashing or forcing heavy work
- Accounts from imports are clamped to sane digit counts, periods, and field sizes, so a malformed file cannot break code generation or lock you out
- Steam traffic follows redirects by hand and only to the same host, so login tokens are never sent to a different server
- Vault files and exported backups are written with owner-only permissions
- Steam alert text no longer shows on the lock screen, sensitive copies are marked so Android does not surface them in the clipboard preview, and the USB permission receiver is not exported
- The YubiKey lookup checks the USB vendor field instead of any matching text, and notify-send arguments can no longer be read as options
- Android needs version 10 or newer. Release builds fail instead of signing with the debug certificate when the upload key is missing, unless a build property allows it
- The main activity is no longer exported, the profile installer receiver and the fingerprint permission are merged out of the release manifest, and the surface audit checks all three
- flutter_secure_storage is updated to version 10, which stores new values with AES-GCM and moves existing stored keys forward on first use

## 0.1.8

- Account icons are matched from the name, and you can pick one or keep a letter
- A Steam card opens QR sign-in and shows how many confirmations are waiting
- Steam confirmation alerts run while the vault is unlocked and stop when it locks

## 0.1.7

- A Steam account can scan the sign-in QR Steam shows on another device and allow or deny that login

## 0.1.6

- Steam enrollment finishes the SMS step with Steam's two-factor request and the server clock
- Confirmations use the device id, the server clock, and the current confirmation request

## 0.1.5

- The wordmark sits closer to the name
- Steam Guard can be enrolled from the vault, including the extra Steam code and the SMS finish
- Steam confirmations can be allowed or denied, and a dead session can be signed in again
- maFile import keeps the identity secret and still drops session cookies
- Seed export leaves out the Steam identity secret and session

## 0.1.4

- PIN entry stays a normal size on desktop, web, and wide or landscape screens
- The lock screen shows when a hardware key is required, including on Android and Linux
- Linux and Windows keep a tray icon with show, lock, and quit

## 0.1.3

- Windows desktop release is a zip of the release build, and it compiles on current MSVC

## 0.1.2

- The release SBOM includes a serial number so GitHub can attest it

## 0.1.1

- Linux release installs libsecret and builds on current Clang
- GHCR images are pushed as OCI layers compressed with zstd
- Smoother mark, a larger Android launcher glyph, and regenerated Android and iOS icons

## 0.1.0

- Offline TOTP, HOTP, and Steam Guard codes for Android, iOS, web, Linux, macOS, and Windows
- Optional PIN or password, biometric unlock, and auto lock
- Guided setup, encrypted backups, seed export, and erase vault
- Imports for otpauth links, Google Authenticator migration, unencrypted Aegis, 2FAS, Bitwarden, and Steam maFiles
- Screenshot blocking, clipboard clearing, and an app switcher cover
- Duress PIN with a calculator or calendar disguise, optional vault wipe, and a matching Android launcher icon
- Pin accounts to the top, next-code preview, and optional keep screen awake
- Hardware key as a second factor with the PIN or password, over USB or NFC, using YubiKey HMAC-SHA1 slot 2
- Rootless container for the web app, with CanvasKit bundled locally and locked down response headers
- AppImage built with the FUSE 3 runtime, Flatpak, and an unsigned iOS package
- Release notes from commits, file SHA-256 sums, and the Android signing certificate SHA-256
- CycloneDX SBOM, OpenVEX, and GitHub build provenance and SBOM attestations
