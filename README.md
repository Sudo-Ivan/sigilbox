<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/wordmark-dark.png">
    <img src="assets/brand/wordmark-light.png" alt="Sigilbox" width="420">
  </picture>
</p>

<p align="center">
  <img src="assets/brand/platform-windows.svg" alt="Windows" width="22" height="22">
  &nbsp;&nbsp;&nbsp;
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="assets/brand/platform-apple-dark.svg">
    <img src="assets/brand/platform-apple-light.svg" alt="Apple" width="22" height="22">
  </picture>
  &nbsp;&nbsp;&nbsp;
  <img src="assets/brand/platform-linux.svg" alt="Linux" width="22" height="22">
  &nbsp;&nbsp;&nbsp;
  <img src="assets/brand/platform-docker.svg" alt="Docker" width="22" height="22">
</p>

<p align="center">
  <a href="https://apps.obtainium.imranr.dev/redirect.html?r=obtainium://add/https://github.com/Sudo-Ivan/sigilbox">
    <img src="https://raw.githubusercontent.com/ImranR98/Obtainium/main/assets/graphics/badge_obtainium.png" alt="Get it on Obtainium" height="60">
  </a>
</p>

Sigilbox makes the six digit login codes that many websites and games ask for after your password. Everything stays on your device. There is no account, no cloud, and no sign up. Codes keep working with the network off.

It handles the usual code types (TOTP and HOTP) and Steam Guard, including approving Steam trades and logins. It runs on Android, iOS, Windows, macOS, Linux, and in the browser.

## Screenshots

<p align="center"><img src="assets/screenshots/accounts.webp" width="260" alt="Account list on a phone with service logos, countdown rings, and live codes"> <img src="assets/screenshots/add.webp" width="260" alt="Add account page with scan, paste, manual, import, and Steam options"></p>
<p align="center"><img src="assets/screenshots/desktop.webp" width="640" alt="Desktop layout with the sidebar and the account grid"></p>

## Install

- Android 10 or newer: add the repo to [Obtainium](https://apps.obtainium.imranr.dev/redirect.html?r=obtainium://add/https://github.com/Sudo-Ivan/sigilbox) with the button above, or download the APK from the [latest release](https://github.com/Sudo-Ivan/sigilbox/releases/latest).
- Windows: download the zip from the release, unzip it, and run `sigilbox.exe`.
- Linux: download the AppImage or the Flatpak from the release.
- iOS: releases ship an unsigned `.ipa`. You need your own signing to install it.
- Browser: you can self host the web app. See [docs/building.md](docs/building.md).

Every release lists SHA-256 sums for each file. Check them before you install.

## Getting started

1. Open the app. A short setup walks you through creating your vault.
2. Choose a PIN or a password. You can add a fingerprint or face unlock on phones.
3. Tap the add button. Choose Scan QR and point the camera at the code a website shows when you turn on two factor login. You can also paste the setup link, type the secret by hand, or import a file.
4. Tap a code to copy it.

Already use another app? Import from Aegis, andOTP, 2FAS, Stratum (Authenticator Pro), Proton Authenticator, Bitwarden, FreeOTP+, Raivo, Google Authenticator, ente Auth, or a Steam maFile, including the encrypted backups of the apps that offer one. Use Import in Settings, or Import a file from the add menu.

Write down your PIN or password and make an encrypted backup. If you forget the passphrase, nobody can recover your codes.

## What it does

- Time based and counter based codes, with the settings sites usually ask for
- Steam Guard: set it up from the app, approve or deny confirmations, and approve a QR login from another device
- Alerts when a Steam confirmation is waiting, while the vault is unlocked
- Icons for common sites and services, picked from the name. You can choose another one or keep a letter
- Pin favorite accounts to the top, and see the next code in the last five seconds
- PIN or password lock, fingerprint or face unlock, and auto lock. The PIN pad also accepts typed and pasted digits
- On Android, biometric unlock is bound to the Keystore. Enrolled fingerprints changing invalidates the key
- A YubiKey as an extra lock, over USB on Linux and Android or NFC on Android and iOS
- Encrypted backups, plus a separate plain export of your seeds. Automatic encrypted backups to a folder you choose, opt-in
- Import from QR code images, and share an account as a QR code after re-entering your passphrase
- Screenshot blocking on Android, a cover in the app switcher, and a clipboard that clears itself
- A duress PIN that opens a fake calculator or calendar, and can wipe the vault
- On Android, the launcher icon and name can change to a calculator or calendar
- On Linux and Windows, a tray icon. Closing the window hides the app. Use the tray menu to show it, lock it, or quit
- On desktop, a sidebar and card grid with keyboard shortcuts for search, add, and lock
- Optional sync between your own devices over your home network
- An optional browser extension that fills codes into web pages. Off by default, paired per browser, linked per domain
- Twelve languages including right-to-left Arabic. Themes, accents, fonts, text sizes, density, and corner styles in Appearance

## Sync

Sync is off by default. Turn it on in Settings, then pair two devices.

To pair, one device shows six words and a QR code. The other scans the QR or types the words. Both screens then show a four digit number. Check that they match and confirm. The code works once and expires after two minutes.

Once paired, your devices find each other on the local network and keep their codes in sync. The newest edit to an account wins. If one device deletes many accounts at once, the other asks before it applies that.

What you should know:

- Sync copies the whole vault, including Steam login tokens, to the devices you pair. It is encrypted and goes straight between your devices. There is no server in the middle.
- It only runs while the app is open and unlocked on both devices, and both must be on the same network.
- Auto sync only runs on networks you mark as trusted, and never on mobile data or a VPN. Sigilbox cannot read the wifi name without the location permission, so it remembers a fingerprint of the network instead.
- Sync is not available in the browser.

[docs/sync.md](docs/sync.md) has the protocol detail.

## Documentation

- [SECURITY.md](SECURITY.md): reporting vulnerabilities, release verification, known limits
- [docs/vault-format.md](docs/vault-format.md): the encrypted container byte layout
- [docs/threat-model.md](docs/threat-model.md): what protects against what, and what it does not
- [docs/sync.md](docs/sync.md): pairing, handshake, merge rules, errors
- [docs/bridge.md](docs/bridge.md): the browser extension, comfort levels, the relay
- [docs/importing.md](docs/importing.md): import formats and limits
- [docs/translating.md](docs/translating.md): how translations work and how to help
- [docs/building.md](docs/building.md): build requirements, packages, self hosting
- [extension/README.md](extension/README.md): the browser extension
- [relay/README.md](relay/README.md): self hosting the bridge relay

## AI disclaimer

Sigilbox is written with large language models under human direction. A person plans the work, reviews the changes, and decides what ships. Linting, static analysis, MobSF scans, and the test suite check the result. None of that replaces an independent security review, and the project has not had one.

## License

Apache License 2.0. See [LICENSE](LICENSE).

Inter, Atkinson Hyperlegible, IBM Plex Sans, IBM Plex Mono, JetBrains Mono, and Noto Sans Arabic are bundled under the SIL Open Font License. See [assets/fonts/OFL.txt](assets/fonts/OFL.txt) and the per-family license files next to it.

Script coverage: Arabic renders everywhere because Noto Sans Arabic is bundled and wired as a font fallback. Cyrillic is covered by the bundled Latin fonts. Chinese, Japanese, and Korean render through system font fallback on Android, Linux, and desktop builds. On web the CSP blocks CDN font downloads and no CJK font is bundled (a full Noto CJK face is several megabytes per script), so CJK text on web depends on what the browser and platform can supply and may show fallback boxes on systems without CJK fonts installed.
