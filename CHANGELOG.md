# Changelog

## 0.4.0

- Twelve languages: English, Spanish, French, German, Portuguese, Italian, Russian, Simplified Chinese, Japanese, Korean, Arabic, and Turkish. Arabic renders right-to-left with a mirrored layout, and Noto Sans Arabic is bundled so Arabic text renders on every platform. The translations were machine-assisted. Native review is welcome, see docs/translating.md
- Appearance settings: themes, accents, fonts, text size, density, and corner styles, with a live preview
- Import reads encrypted and plain exports from more authenticator apps: 2FAS, Stratum (Authenticator Pro), Proton Authenticator, Bitwarden, FreeOTP+, Raivo, and Google Authenticator migration links join the existing Aegis, andOTP, and Steam maFile readers
- Accounts can be imported from QR code images, a screenshot or photo of a setup code. An account can be shared as a QR code after re-entering the passphrase
- Automatic encrypted backups to a folder you choose, opt-in, with a keep count. The copies stay protected by the vault passphrase that was current when each copy was made, so an older backup may need an older passphrase
- On Android, biometric unlock is now bound to the Keystore. The key only works inside a successful biometric prompt, uses StrongBox where available, and dies when the enrolled biometrics change. Because the key is new, fingerprint or face unlock has to be turned on again after this update
- The PIN pad accepts typed digits, numpad keys, and pasted numbers alongside taps
- Accounts carry a websites field, used by the browser bridge for domain matching
- The browser bridge: an opt-in websocket server in the app, a Chrome and Firefox extension, and a small self-hostable relay. Paired browsers can fill one time codes into linked domains, with per-fill, while-active, or while-unlocked comfort levels. Everything is end to end encrypted and off by default. See docs/bridge.md before turning it on
- The extension can protect its identity key with a passcode, and pair through a relay when the app and the browser are not on the same network
- CI now builds and tests the extension and the relay, compile-checks the Android build, and runs part of the test suite in a browser so web-only bugs get caught
- Fixes found along the way: settings rows with long translations no longer overflow their cards, and section headers ellipsize instead of breaking the layout

## 0.3.0

- The app has a new look. Phones get a single column with a floating add button and a full screen add page. Desktops get a sidebar, a card grid, and an add menu anchored to its button
- Every bottom sheet is gone. Pickers and menus are dialogs or popup menus now
- Each card shows a countdown ring around the service logo. The arc shrinks as the code ages and turns red near the end of the period
- Copying a code confirms inline on the card instead of a snackbar
- Keyboard shortcuts on desktop: Ctrl+N adds an account, Ctrl+F searches, Escape closes menus. Buttons show their shortcut in the tooltip
- Settings, the lock screen, the setup flow, the sync screen, and the scan screen share the same restyled cards and spacing. The PIN pad uses round ring keys and shakes on a wrong PIN
- Desktop windows open at 1100 by 720 and can shrink to 800 by 560
- If saving the vault fails, a banner stays at the top of the list with a retry action. Changes are kept in memory and the write is retried on the next edit and after the next unlock
- A vault that cannot be read at boot lands on a recovery screen with import backup and an explicit start fresh option, instead of a dead end
- Unexpected errors in release builds show a calm error card rather than the red framework box. Hardware key reads time out after 45 seconds and biometric prompts after 60, so a stuck device cannot freeze the app
- Import failures spell out what happened: wrong backup password, file too large, unsupported format, or how many entries were skipped
- Steam answers that are not valid JSON no longer surface a raw parser error, and numbers in vault or import data that are infinite or not a number fall back to safe defaults on every platform. Both were real bugs the web build would have hit
- Android hardening: taps are dropped when another window obscures the app, overlay windows are hidden on Android 12 and newer, autofill is disabled, recent tasks no longer keep a screenshot, and release builds strip log calls and ship obfuscated with separate debug symbols
- Linux hardening: the process runs inside a Landlock sandbox. It cannot read your home directory, SSH keys, or other applications' data. The process is also non-dumpable and refuses new privileges. Settings shows the sandbox status, and SIGILBOX_NO_SANDBOX=1 turns Landlock off if it ever gets in the way
- The Flatpak now has network access for Steam and sync, plus device access for hardware keys
- The favorites filter in the sidebar actually shows favorites. It never matched anything before
- Many new tests, including the first ones that run in a browser so web-only bugs get caught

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
