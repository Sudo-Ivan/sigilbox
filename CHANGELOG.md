# Changelog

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
