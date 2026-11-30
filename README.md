# Sigilbox

Offline authenticator for TOTP, HOTP, and Steam Guard. Runs on Android, iOS, Windows, macOS, Linux, and in the browser. No account, no cloud. Codes keep working with the network off.

<p align="center"><img src="assets/screenshots/accounts.webp" width="260" alt="Account list on a phone"> <img src="assets/screenshots/add.webp" width="260" alt="Add account page"></p>

- TOTP and HOTP codes, and Steam Guard with confirmations and QR login
- PIN or password lock, fingerprint or face unlock, YubiKey, and a duress PIN that opens a fake calculator or calendar
- Encrypted backups, automatic backups to a folder, and import from Aegis, andOTP, 2FAS, Stratum, Proton, Bitwarden, FreeOTP+, Raivo, Google Authenticator, ente Auth, and Steam maFiles
- Optional sync between your own devices over the local network
- Optional browser extension that fills codes, with a self-hostable relay
- Twelve languages, themes, and font and size settings

## Install

Get the files from the [latest release](https://github.com/Sudo-Ivan/sigilbox/releases/latest), or add the repo to [Obtainium](https://apps.obtainium.imranr.dev/redirect.html?r=obtainium://add/https://github.com/Sudo-Ivan/sigilbox) on Android.

- Android 10 or newer: the APK
- Windows: the zip, then run `sigilbox.exe`
- Linux: the AppImage or the Flatpak
- iOS: an unsigned `.ipa` that needs your own signing
- Browser: self host the web app, see [docs/building.md](docs/building.md)

Check the files before you install them:

```sh
sha256sum -c --ignore-missing SHA256SUMS
```

## Build

```sh
flutter pub get
flutter test
flutter run
```

Requirements, platform packages, and self hosting are in [docs/building.md](docs/building.md).

## Documentation

- [SECURITY.md](SECURITY.md): reporting, release verification, known limits
- [docs/threat-model.md](docs/threat-model.md) and [docs/vault-format.md](docs/vault-format.md)
- [docs/sync.md](docs/sync.md) and [docs/bridge.md](docs/bridge.md)
- [docs/importing.md](docs/importing.md)
- [docs/architecture.md](docs/architecture.md) and [docs/translating.md](docs/translating.md)
- [extension/README.md](extension/README.md) and [relay/README.md](relay/README.md)

## AI disclaimer

Sigilbox is written with large language models under human direction. A person plans the work, reviews the changes, and decides what ships. Linting, static analysis, MobSF scans, and the test suite check the result. None of that replaces an independent security review, and the project has not had one.

## License

Apache License 2.0. See [LICENSE](LICENSE). The bundled fonts use the SIL Open Font License, see [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
