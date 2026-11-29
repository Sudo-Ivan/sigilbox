# Changelog

## 1.2.0

- Centered wordmark for light and dark backgrounds
- Pin accounts to the top and preview the next code in the last five seconds
- Optional keep screen awake while the app is open
- Hardware key as a second factor with the PIN or password, over USB or NFC, using YubiKey HMAC-SHA1 slot 2
- AppImage built with the FUSE 3 runtime, Flatpak, and an unsigned iOS package in the release workflow
- Supply chain files for the release: CycloneDX SBOM, OpenVEX, and GitHub build provenance and SBOM attestations
- Release notes list commit sections, file SHA-256 sums, and the Android signing certificate SHA-256

## 1.1.0

- Guided setup before the first vault is created
- Erase vault from settings, after a passphrase check, and return to setup

## 1.0.0

- First release for Android, iOS, web, Linux, macOS, and Windows
- TOTP, HOTP, and Steam Guard codes
- Optional PIN or password, biometric unlock, and auto lock
- Encrypted backups, seed export, and imports from otpauth links, Google Authenticator migration, Aegis, 2FAS, Bitwarden, and Steam maFiles
- Screenshot blocking, clipboard clearing, and an app switcher cover
- Duress PIN with a calculator or calendar disguise and an optional vault wipe
- Android launcher icon can switch to a calculator or calendar
