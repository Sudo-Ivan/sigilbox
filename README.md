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

Sigilbox is an offline authenticator for phones, desktops, and the browser. It keeps TOTP, HOTP, and Steam Guard codes on the device.

> [!WARNING]
> Sigilbox is personal software. It is built using LLMs with human direction and supervision. Use it at your own risk.
> Linting, static analysis, dynamic analysis, and tests are used to check the app. They are not an independent security review.

## Features

- TOTP codes with SHA-1, SHA-256, or SHA-512, 6 to 8 digits, and a 15, 30, or 60 second period
- HOTP codes with a counter you advance after a site consumes one
- Steam Guard codes, enrollment, QR sign-in, and trade confirmations
- Account icons matched from the name, with a manual pick or a letter
- Steam confirmation alerts while the vault is unlocked
- A short setup before the first vault, then an optional PIN or password, biometric unlock, and auto lock
- A YubiKey HMAC-SHA1 slot as a second factor, over USB on Linux and Android or NFC on Android and iOS
- Pin accounts to the top, and show the next code during the last five seconds
- Optional keep screen awake while Sigilbox is open
- Encrypted backups and a separate seed export
- Imports for otpauth links, Google Authenticator migration links, unencrypted Aegis JSON, 2FAS services, Bitwarden items, and Steam maFiles
- Screenshot blocking on Android, a cover in the app switcher, and optional clipboard clearing
- A duress PIN that opens a calculator or calendar and can wipe the local vault
- An Android launcher icon and label that can switch to a calculator or calendar
- A tray icon on Linux and Windows. Closing the window hides the app. The tray menu can show it, lock the vault, or quit
- Optional device to device sync over the local network, paired with a one time code

## Security model

Account secrets live in a vault sealed with AES-256-GCM. The data key is random. When you set a PIN or password, Argon2id wraps that key using 19 MiB of memory, 2 iterations, and parallelism 1. The operating system secure store holds the raw key only when you skip a passphrase, or when biometric unlock is on.

A browser vault always needs a passphrase. Browsers do not offer a hardware keystore, so only the wrapped vault stays in local storage. A hardware key cannot be enrolled in the browser. Release web builds bundle CanvasKit in the app, omit source maps, and send a content security policy that allows WebAssembly from the same origin only.

When a hardware key is enrolled, the PIN or password is not enough on its own. Unlock also needs a fresh HMAC-SHA1 from slot 2, over USB or NFC. That response is mixed into the wrap key and is not stored. Biometric unlock is turned off while a hardware key is enrolled, because a stored data key would skip the key. The duress PIN still uses only the passphrase, so it works without the key. macOS, Windows, and the browser do not read the key.

Android turns on `FLAG_SECURE` by default, refuses auto backup, and ships the release build through R8. The release manifest requests the camera, biometric, vibration, NFC, internet, and notification permissions. Internet is used for Steam enrollment, confirmations, QR sign-in, and confirmation alerts. Codes still work with the network off. The camera permission is used only while a QR scan is open. Alerts run only while the vault is unlocked.

A duress PIN does not unlock the vault. If wipe is on, that PIN deletes the local vault and leaves the disguise in place. Restore from an encrypted backup afterward. The disguise is for a casual look at the home screen. Android settings can still show the Sigilbox package name.

Steam enrollment asks for the account password, then an email code, a current authenticator code, or a mobile approval when Steam requires one. An SMS code finishes the move. The revocation code is shown so it can be written down. The shared secret, identity secret, device id, and session stay in the encrypted vault. A seed export keeps the shared secret and leaves out the identity secret and the session. From a Steam account you can allow or deny confirmations, and scan the sign-in QR Steam shows on another device. The account card has those actions. While the vault is unlocked, Sigilbox can notify you when a confirmation is waiting. The browser cannot call Steam, so enrollment, confirmations, QR sign-in, and alerts are in the phone and desktop apps. Account icons are chosen from the issuer or account name. You can pick a different icon, or a letter.

Steam maFiles import the shared secret, identity secret, account name, Steam ID, device id, and revocation code. Session cookies are dropped.

There is no forgotten-passphrase recovery. Keep an encrypted backup, and its password, somewhere else. This project has not had an independent security review.

## Sync

Sync is off by default. When you turn it on, Sigilbox copies the whole vault to your other devices. That includes Steam login tokens. Everything moves encrypted end to end over your local network. There are no servers and no cloud. Sync only runs while both apps are open and both vaults are unlocked.

Pairing uses a one time code. One device shows six words and a QR. The other device scans or types them. Both devices then show the same four digit number, and each person confirms it matches. The code works once and expires after two minutes.

Devices find each other with a small broadcast on the local network. The broadcast carries a keyed tag, not a name or a key, so other devices on the network learn nothing about the pairing. After the first sync, changes move on their own: a few seconds after you edit an account, every few minutes while a paired device is around, and when you join a trusted network.

Auto sync only runs on networks you trust. You trust a network while connected to it. Sigilbox cannot read the wifi name, because Android requires the location permission for that and this app does not ask for it. Instead it remembers a fingerprint made from the gateway address and the network range. Sync never runs on cellular or on a VPN-only connection.

Limits. Both devices must be open and unlocked at the same time, on the same network. Sync is not in the web app. If one device deletes many accounts, the other asks before applying the same deletions. If two edits conflict, the newer edit wins, with a consistent tie break so both sides agree.

## Backup file

An encrypted backup starts with the ASCII magic `SGX1`, a header length, a JSON header, a 12 byte nonce, and AES-256-GCM ciphertext. The header records the Argon2id parameters, the salt, and the wrapped data key. The on-device vault uses the same container. A backup always asks for a passphrase of at least 8 characters, which can differ from the daily PIN.

A seed export is JSON with `"kind": "sigilbox-seeds"`. It is not encrypted. Steam identity secrets and sessions are left out of it. An encrypted backup keeps them.

## Packages

Android release builds are arm64 APKs. iOS release builds are unsigned `.ipa` archives produced with `flutter build ios --release --no-codesign`. A signed store build needs an Apple signing identity that is not in this repository.

Linux releases include an AppImage that uses the upstream FUSE 3 type 2 runtime, and a Flatpak. Build them locally with `sh tool/package_appimage.sh` and `sh tool/package_flatpak.sh` after the Linux bundle exists.

Windows releases are a zip of the desktop build. Unzip it and run `sigilbox.exe`. Linux and Windows builds add a tray icon. Closing the window hides Sigilbox, and Quit is on the tray menu.

Each GitHub release lists file SHA-256 sums and the Android signing certificate SHA-256. Obtainium and App Verifier use that certificate to check an update. The certificate is the upload key when `android/key.properties` is present, and the debug key otherwise. A CycloneDX SBOM, an OpenVEX document from the OSV API, and GitHub build provenance and SBOM attestations are attached to the tag.

## Self hosting

The container serves the web app and does not store vaults. Codes stay in the browser that opens the page.

```bash
podman build -t sigilbox:0.2.0 .
podman run --rm --read-only --cap-drop=ALL --security-opt=no-new-privileges --user 65532:65532 --tmpfs /tmp:rw,nosuid,nodev,noexec,size=32m -p 127.0.0.1:8080:8080 sigilbox:0.2.0
```

`podman compose up --build` uses the same limits. The process listens on port 8080 as user 65532, with every capability dropped and a read only root filesystem. Put TLS in front of it before you publish it past localhost.

The build stage is Chainguard Wolfi. The runtime stage is Chainguard nginx, which has no shell. Web resources are copied into the image. The server denies framing, sets a same origin content security policy, and allows the camera only for QR import.

## Build

```bash
flutter pub get
flutter test
flutter run
```

Android builds need a JDK that Gradle 9.5 can run. JDK 21 works. JDK 27 does not yet, because Gradle cannot read those class files. If `java -version` is newer, point `JAVA_HOME` at a JDK 21 install before `flutter build apk`.

Linux builds need GTK 3 and libsecret.

Windows builds need Visual Studio with the desktop C++ workload. `flutter build windows --release` writes the app under `build/windows/x64/runner/Release`.

Redraw the marks with `python3 tool/render_brand.py`, then `dart run flutter_launcher_icons`.

## License

Apache License 2.0. See [LICENSE](LICENSE).

Inter is bundled under the SIL Open Font License. See [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
