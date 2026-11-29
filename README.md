<p align="center">
  <img src="assets/brand/wordmark.png" alt="Sigilbox" width="640">
</p>

Sigilbox is an offline authenticator for phones, desktops, and the browser. It keeps TOTP, HOTP, and Steam Guard codes on the device.

## Features

- TOTP codes with SHA-1, SHA-256, or SHA-512, 6 to 8 digits, and a 15, 30, or 60 second period
- HOTP codes with a counter you advance after a site consumes one
- Steam Guard codes using the same alphabet and vectors as [steam-guard-cli](https://github.com/Sudo-Ivan/steam-guard-cli)
- Optional PIN or password, biometric unlock, and auto lock
- Encrypted backups and a separate seed export
- Imports for otpauth links, Google Authenticator migration links, unencrypted Aegis JSON, 2FAS services, Bitwarden items, and Steam maFiles
- Screenshot blocking on Android, a cover in the app switcher, and optional clipboard clearing
- A duress PIN that opens a calculator or calendar and can wipe the local vault
- An Android launcher icon and label that can switch to a calculator or calendar

## Security model

Account secrets live in a vault sealed with AES-256-GCM. The data key is random. When you set a PIN or password, Argon2id wraps that key using 19 MiB of memory, 2 iterations, and parallelism 1. The operating system secure store holds the raw key only when you skip a passphrase, or when biometric unlock is on.

A browser vault always needs a passphrase. Browsers do not offer a hardware keystore, so only the wrapped vault stays in local storage.

Android turns on `FLAG_SECURE` by default, refuses auto backup, and ships the release build through R8. The release manifest does not request network access. The camera permission is used only while a QR scan is open.

A duress PIN does not unlock the vault. If wipe is on, that PIN deletes the local vault and leaves the disguise in place. Restore from an encrypted backup afterward. The disguise is for a casual look at the home screen. Android settings can still show the Sigilbox package name.

Steam maFiles import the shared secret, account name, Steam ID, and revocation code. Session cookies and the identity secret are dropped. Trade confirmations are not implemented.

There is no forgotten-passphrase recovery. Keep an encrypted backup, and its password, somewhere else. This project has not had an independent security review.

## Backup file

An encrypted backup starts with the ASCII magic `SGX1`, a header length, a JSON header, a 12 byte nonce, and AES-256-GCM ciphertext. The header records the Argon2id parameters, the salt, and the wrapped data key. The on-device vault uses the same container. A backup always asks for a passphrase of at least 8 characters, which can differ from the daily PIN.

A seed export is JSON with `"kind": "sigilbox-seeds"`. It is not encrypted.

## Build

```bash
flutter pub get
flutter test
flutter run
```

Android builds need a JDK that Gradle 9.5 can run. JDK 21 works. JDK 27 does not yet, because Gradle cannot read those class files. If `java -version` is newer, point `JAVA_HOME` at a JDK 21 install before `flutter build apk`.

Redraw the marks with `python3 tool/render_brand.py`, then `dart run flutter_launcher_icons`.

## License

Apache License 2.0. See [LICENSE](LICENSE).

Inter is bundled under the SIL Open Font License. See [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
