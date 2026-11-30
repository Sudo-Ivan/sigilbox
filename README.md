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
- Browser: you can self host the web app. See [Self hosting](#self-hosting).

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
- PIN or password lock, fingerprint or face unlock, and auto lock
- A YubiKey as an extra lock, over USB on Linux and Android or NFC on Android and iOS
- Encrypted backups, plus a separate plain export of your seeds
- Screenshot blocking on Android, a cover in the app switcher, and a clipboard that clears itself
- A duress PIN that opens a fake calculator or calendar, and can wipe the vault
- On Android, the launcher icon and name can change to a calculator or calendar
- On Linux and Windows, a tray icon. Closing the window hides the app. Use the tray menu to show it, lock it, or quit
- On desktop, a sidebar and card grid with keyboard shortcuts for search, add, and lock
- Optional sync between your own devices over your home network

## Sync

Sync is off by default. Turn it on in Settings, then pair two devices.

To pair, one device shows six words and a QR code. The other scans the QR or types the words. Both screens then show a four digit number. Check that they match and confirm. The code works once and expires after two minutes.

Once paired, your devices find each other on the local network and keep their codes in sync. The newest edit to an account wins. If one device deletes many accounts at once, the other asks before it applies that.

What you should know:

- Sync copies the whole vault, including Steam login tokens, to the devices you pair. It is encrypted and goes straight between your devices. There is no server in the middle.
- It only runs while the app is open and unlocked on both devices, and both must be on the same network.
- Auto sync only runs on networks you mark as trusted, and never on mobile data or a VPN. Sigilbox cannot read the wifi name without the location permission, so it remembers a fingerprint of the network instead.
- Sync is not available in the browser.

## Technical details

The rest of this file is for people who want to check how it works or build it.

### Security model

Account secrets live in a vault sealed with AES-256-GCM. The data key is random. When you set a PIN or password, Argon2id wraps that key using 64 MiB of memory, 3 iterations, and parallelism 1 for new vaults. Vaults created by older versions keep the parameters they were made with. The operating system secure store holds the raw key only when you skip a passphrase, or when biometric unlock is on.

A browser vault always needs a passphrase. Browsers do not offer a hardware keystore, so only the wrapped vault stays in local storage. A hardware key cannot be enrolled in the browser. Release web builds bundle CanvasKit in the app, omit source maps, and send a content security policy that allows WebAssembly from the same origin only.

When a hardware key is enrolled, the PIN or password is not enough on its own. Unlock also needs a fresh HMAC-SHA1 from slot 2, over USB or NFC. That response is mixed into the wrap key and is not stored. Biometric unlock is turned off while a hardware key is enrolled, because a stored data key would skip the key. The duress PIN still uses only the passphrase, so it works without the key. macOS, Windows, and the browser do not read the key.

Android turns on `FLAG_SECURE` by default, refuses auto backup, drops taps while another window sits on top, hides overlay windows, keeps itself out of autofill and the recents screenshot, and ships the release build through R8 with obfuscation and stripped log calls. The release manifest requests the camera, biometric, vibration, NFC, internet, notification, and network state permissions. Internet is used for Steam enrollment, confirmations, QR sign-in, confirmation alerts, and sync. The camera permission is used only while a QR scan is open. Alerts and sync run only while the vault is unlocked.

A duress PIN does not unlock the vault. If wipe is on, that PIN deletes the local vault and leaves the disguise in place. Restore from an encrypted backup afterward. The disguise is for a casual look at the home screen. Android settings can still show the Sigilbox package name.

Steam enrollment asks for the account password, then an email code, a current authenticator code, or a mobile approval when Steam requires one. An SMS code finishes the move. The revocation code is shown so it can be written down. The shared secret, identity secret, device id, and session stay in the encrypted vault. A seed export keeps the shared secret and leaves out the identity secret and the session. The browser cannot call Steam, so enrollment, confirmations, QR sign-in, and alerts are in the phone and desktop apps.

Steam maFiles import the shared secret, identity secret, account name, Steam ID, device id, and revocation code. Session cookies are dropped.

There is no forgotten-passphrase recovery.

### Linux hardening

On Linux the process locks itself down before the interface starts. It sets no_new_privs, marks itself non-dumpable so other processes with the same user cannot read its memory, and turns off core dumps. When the kernel supports Landlock, the process then loses filesystem access outside a small allow list. It can still reach its own bundle, system libraries, device nodes, its data directory, the runtime sockets the desktop needs, and the user directories picked for import and export. Everything else in the home directory, including SSH keys, browser profiles, and other applications' data, is unreadable even if a vulnerability compromises the app. Network access is not restricted because Landlock cannot express what sync needs. Set SIGILBOX_NO_SANDBOX=1 in the environment to turn off only the Landlock part. Inside Flatpak the step is skipped because Flatpak already confines the app, and the Flatpak uses the file chooser portal for import and export instead of direct filesystem access. The Flatpak asks for network access for Steam and sync, secret service and notification access, and device access so the YubiKey hidraw nodes can be opened.

### Sync protocol

Devices connect over TCP on the local network. Each side sends a fresh X25519 key, derives session keys with HKDF-SHA256, and then proves its identity with an Ed25519 signature over the handshake. Frames are AES-256-GCM with a counter nonce. After pairing, each device only accepts the public keys it pinned. During pairing the one time code is mixed into the key derivation, and a pairing session accepts exactly one attempt.

Discovery uses a UDP broadcast on port 47891. The broadcast holds a short keyed tag that only paired devices can match. Unknown devices on the network learn nothing from it.

### Backup file

An encrypted backup starts with the ASCII magic `SGX1`, a header length, a JSON header, a 12 byte nonce, and AES-256-GCM ciphertext. The header records the Argon2id parameters, the salt, and the wrapped data key. Since format version 2 the header is authenticated: it feeds into the encryption as additional data, so editing any header field makes the file fail to open. The on-device vault uses the same container. A backup always asks for a passphrase of at least 8 characters, which can differ from the daily PIN.

A seed export is JSON with `"kind": "sigilbox-seeds"`. It is not encrypted. Steam identity secrets and sessions are left out of it. An encrypted backup keeps them.

### Packages

Android release builds are arm64 APKs. iOS release builds are unsigned `.ipa` archives produced with `flutter build ios --release --no-codesign`. A signed store build needs an Apple signing identity that is not in this repository.

Linux releases include an AppImage that uses the upstream FUSE 3 type 2 runtime, and a Flatpak. Build them locally with `sh tool/package_appimage.sh` and `sh tool/package_flatpak.sh` after the Linux bundle exists.

Windows releases are a zip of the desktop build. Unzip it and run `sigilbox.exe`. Linux and Windows builds add a tray icon. Closing the window hides Sigilbox, and Quit is on the tray menu.

Each GitHub release lists file SHA-256 sums and the Android signing certificate SHA-256. Obtainium and App Verifier use that certificate to check an update. The certificate is the upload key. Release builds fail without it. A CycloneDX SBOM, an OpenVEX document from the OSV API, and GitHub build provenance and SBOM attestations are attached to the tag.

### Self hosting

The container serves the web app and does not store vaults. Codes stay in the browser that opens the page.

```bash
podman build -t sigilbox:0.3.0 .
podman run --rm --read-only --cap-drop=ALL --security-opt=no-new-privileges --user 65532:65532 --tmpfs /tmp:rw,nosuid,nodev,noexec,size=32m -p 127.0.0.1:8080:8080 sigilbox:0.3.0
```

`podman compose up --build` uses the same limits. The process listens on port 8080 as user 65532, with every capability dropped and a read only root filesystem. Put TLS in front of it before you publish it past localhost.

The build stage is Chainguard Wolfi. The runtime stage is Chainguard nginx, which has no shell. Web resources are copied into the image. The server denies framing, sets a same origin content security policy, and allows the camera only for QR import.

### Build

```bash
flutter pub get
flutter test
flutter run
```

Android builds need a JDK that Gradle 9.5 can run. JDK 21 works. JDK 27 does not yet, because Gradle cannot read those class files. If `java -version` is newer, point `JAVA_HOME` at a JDK 21 install before `flutter build apk`.

Linux builds need GTK 3 and libsecret.

Windows builds need Visual Studio with the desktop C++ workload. `flutter build windows --release` writes the app under `build/windows/x64/runner/Release`.

Redraw the marks with `python3 tool/render_brand.py`, then `dart run flutter_launcher_icons`.

## AI disclaimer

Sigilbox is written with large language models under human direction. A person plans the work, reviews the changes, and decides what ships. Linting, static analysis, MobSF scans, and the test suite check the result. None of that replaces an independent security review, and the project has not had one.

## License

Apache License 2.0. See [LICENSE](LICENSE).

Inter, Atkinson Hyperlegible, IBM Plex Sans, IBM Plex Mono, JetBrains Mono, and Noto Sans Arabic are bundled under the SIL Open Font License. See [assets/fonts/OFL.txt](assets/fonts/OFL.txt) and the per-family license files next to it.

Script coverage: Arabic renders everywhere because Noto Sans Arabic is bundled and wired as a font fallback. Cyrillic is covered by the bundled Latin fonts. Chinese, Japanese, and Korean render through system font fallback on Android, Linux, and desktop builds. On web the CSP blocks CDN font downloads and no CJK font is bundled (a full Noto CJK face is several megabytes per script), so CJK text on web depends on what the browser and platform can supply and may show fallback boxes on systems without CJK fonts installed.
