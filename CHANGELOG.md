# Changelog

All notable changes to Sigilbox are recorded here. Versions follow Semantic Versioning.

## 0.4.1 - 2026-11-30

### Changed

- Battery use drops while the app is hidden. The code clock stops, Steam confirmation polling slows from 30 seconds to 2 minutes, and network probes slow from 5 to 30 seconds. The browser extension closes an unused connection after 2 minutes instead of pinging forever. See docs/architecture.md for the timer table

### Fixed

- The extension's Settings button failed with "Could not create an options page" because the manifest did not declare the options page. It does now, and a test checks it
- The macOS entitlements files were not valid property lists since 0.2.0, so a macOS build could not be signed. They are valid again, and now include the network client and server entitlements and file access for import and export. The surface audit parses them

### Security

- The inline fill button in the browser extension ignores clicks made by page scripts, so a page can no longer trigger a fill without a real click
- Bridge approval prompts show the browser name stored at pairing, not the name a connecting browser sends
- The release workflow runs with read-only tokens except in the publish job. All workflow actions are pinned to commit hashes, and Dependabot watches actions, pub, npm, and Docker
- The Docker base images are pinned by digest and the Flutter version is pinned to 3.50.1 in CI and the Dockerfile

## 0.4.0 - 2026-11-30

### Added

- Twelve languages: English, Spanish, French, German, Portuguese, Italian, Russian, Simplified Chinese, Japanese, Korean, Arabic, and Turkish. Arabic renders right-to-left with a mirrored layout. The translations were machine-assisted. Native review is welcome, see docs/translating.md
- Appearance settings for themes, accents, fonts, text size, density, code size, and corner styles, with a live preview
- Import reads encrypted and plain exports from more authenticator apps: 2FAS, Stratum (Authenticator Pro), Proton Authenticator, Bitwarden, FreeOTP+, Raivo, and Google Authenticator migration links join the existing Aegis, andOTP, and Steam maFile readers
- Accounts can be imported from QR code images, a screenshot or photo of a setup code. An account can be shared as a QR code after re-entering the passphrase
- Automatic encrypted backups to a folder you choose, opt-in, with a keep count. The copies stay protected by the vault passphrase that was current when each copy was made, so an older backup may need an older passphrase
- Accounts carry a websites field, used by the browser bridge for domain matching
- The browser bridge: an opt-in websocket server in the app, a Chrome and Firefox extension, and a small self-hostable relay. Paired browsers can fill one time codes into linked domains, with per-fill, while-active, or while-unlocked comfort levels. Everything is end to end encrypted and off by default. See docs/bridge.md before turning it on
- The extension can protect its identity key with a passcode, and pair through a relay when the app and the browser are not on the same network
- CI builds and tests the extension and the relay, compile-checks the Android build, and runs part of the test suite in a browser

### Changed

- On Android, biometric unlock is now bound to the Keystore. The key only works inside a successful biometric prompt, uses StrongBox where available, and dies when the enrolled biometrics change. Because the key is new, fingerprint or face unlock has to be turned on again after this update
- The PIN pad accepts typed digits, numpad keys, and pasted numbers alongside taps
- The extension uses pnpm 12 with an exact package-manager pin, a frozen lockfile, release-age checks, build-script review, and exotic dependency blocking
- Internal: the vault controller, sync and bridge services, large screens, and the importers are split into smaller files with no change in behavior. docs/architecture.md describes the layout
- Dependency updates: material_ui 1.12.0, ws 8.23.1, typescript-eslint 8.74.0, eslint 9.39.4

### Fixed

- Settings rows with long translations no longer overflow their cards, and section headers ellipsize instead of breaking the layout
- Vault writes are serialized so overlapping edits cannot complete in the wrong order
- Concurrent encrypted sync sends preserve frame order and no longer reuse frame counters
- Sync repeating timers are removed after firing instead of accumulating during long sessions
- Bridge QR pairing accepts the websocket links the app emits, uses the LAN address when LAN serving is active, and relay pairing connects to the pairing room
- Bridge site linking uses the same account fields on both sides and returns the linked account to the extension
- Bridge denial reasons decode correctly in the extension, and background pings no longer race fill requests
- The inline fill button content script is registered when the option is enabled, restored after the service worker starts, and scans the page at a bounded rate
- Timed-out extension websocket attempts close their sockets, and forgetting a browser removes its relay room state
- Relay connection accounting counts each socket teardown once and removes empty per-IP entries
- Sync and bridge network probes are disposed with their services, and the app controller disposes both services
- Sync and bridge listener setup is serialized, so simultaneous network or settings changes cannot bind duplicate listeners or relay rooms
- Per-source sync and bridge failure maps are bounded, so hostile networks cannot grow them without limit
- QR image decoding applies its pixel budget while decoding, before an oversized image can allocate its full bitmap
- A bridge approval is checked again before the code is sent, so unlinking the site while the prompt is open blocks the fill
- The extension dependency tree no longer carries vulnerable minimatch versions
- Relay settings reject room paths, and older saved room URLs are reduced to the relay base before the correct room is derived
- Browser approval dialogs close themselves on timeout without popping unrelated routes, and dismissing one counts as a decline
- Removing a passphrase, hardware key, duress PIN, or trusted sync network now asks for confirmation first

## 0.3.0 - 2026-11-30

### Added

- The app has a new look. Phones get a single column with a floating add button and a full screen add page. Desktops get a sidebar, a card grid, and an add menu anchored to its button
- Each card shows a countdown ring around the service logo. The arc shrinks as the code ages and turns red near the end of the period
- Keyboard shortcuts on desktop: Ctrl+N adds an account, Ctrl+F searches, Escape closes menus. Buttons show their shortcut in the tooltip
- If saving the vault fails, a banner stays at the top of the list with a retry action. Changes are kept in memory and the write is retried on the next edit and after the next unlock
- A vault that cannot be read at boot lands on a recovery screen with import backup and an explicit start fresh option
- Import failures spell out what happened: wrong backup password, file too large, unsupported format, or how many entries were skipped
- Many new tests, including the first ones that run in a browser so web-only bugs get caught

### Changed

- Every bottom sheet is gone. Pickers and menus are dialogs or popup menus now
- Copying a code confirms inline on the card
- Settings, the lock screen, the setup flow, the sync screen, and the scan screen share the same restyled cards and spacing. The PIN pad uses round ring keys and shakes on a wrong PIN
- Desktop windows open at 1100 by 720 and can shrink to 800 by 560
- Unexpected errors in release builds show a calm error card rather than the red framework box. Hardware key reads time out after 45 seconds and biometric prompts after 60, so a stuck device cannot freeze the app
- The Flatpak now has network access for Steam and sync, plus device access for hardware keys

### Fixed

- Steam answers that are not valid JSON no longer surface a raw parser error
- Numbers in vault or import data that are infinite or not a number fall back to safe defaults on every platform
- The favorites filter in the sidebar shows favorites. It never matched anything before

### Security

- Android hardening: taps are dropped when another window obscures the app, overlay windows are hidden on Android 12 and newer, autofill is disabled, recent tasks no longer keep a screenshot, and release builds strip log calls and ship obfuscated with separate debug symbols
- Linux hardening: the process runs inside a Landlock sandbox. It cannot read your home directory, SSH keys, or other applications' data. The process is also non-dumpable and refuses new privileges. Settings shows the sandbox status, and SIGILBOX_NO_SANDBOX=1 turns Landlock off if it ever gets in the way

## 0.2.1 - 2026-11-29

### Added

- The README shows two screenshots of the app

### Changed

- flutter_secure_storage moves to version 11. That release drops the automatic migration of keys written before version 10, so if you are upgrading from before 0.2.0, install 0.2.0 first and open the app once, or keep a backup file ready. Without that, a vault with no passphrase or a biometric key asks you to import a backup
- New vaults and backups use stronger Argon2id defaults, 64 MiB of memory and 3 iterations. Existing vaults keep the parameters they were created with
- New PINs need 6 to 12 digits, up from 4. Shorter PINs on existing vaults still unlock. When you pick a PIN the app now warns that a copied vault file can be guessed quickly, and that a password or hardware key is stronger
- Vault writes replace the file more carefully. The old copy is kept as a backup during the write and restored automatically if the vault file ever goes missing

### Fixed

- The browser build shows live codes again. A 64 bit counter operation that web builds cannot run made every code fall back to dashes

### Security

- The vault file format is now version 2. The header is authenticated, so editing the Argon2 parameters, the purpose, the hardware slot, or the version number makes the file fail to open. Vaults upgrade themselves after the next unlock, backups write in the new format, and imports still read the old one

## 0.2.0 - 2026-11-29

### Added

- Account icons use the Simple Icons logo pack, searchable in the picker. Brands the pack no longer carries keep the letter mark
- Device to device sync over the local network, off by default. Pairing uses six words or a QR and a four digit confirmation. The vault stays encrypted end to end, sync only runs while both devices are open and unlocked, and never on cellular or a VPN. Auto sync is limited to networks you trust, remembered by a network fingerprint instead of the wifi name so no location permission is needed. Large deletions ask before they apply

### Fixed

- Imported backup files are checked before use. Hostile Argon2 parameters, bad salt or key sizes, and malformed hardware records are rejected instead of crashing or forcing heavy work
- Accounts from imports are clamped to sane digit counts, periods, and field sizes, so a malformed file cannot break code generation or lock you out
- Steam traffic follows redirects by hand and only to the same host, so login tokens are never sent to a different server

### Security

- Vault files and exported backups are written with owner-only permissions
- Steam alert text no longer shows on the lock screen, sensitive copies are marked so Android does not surface them in the clipboard preview, and the USB permission receiver is not exported
- The YubiKey lookup checks the USB vendor field instead of any matching text, and notify-send arguments can no longer be read as options
- Android needs version 10 or newer. Release builds fail instead of signing with the debug certificate when the upload key is missing, unless a build property allows it
- The main activity is no longer exported, the profile installer receiver and the fingerprint permission are merged out of the release manifest, and the surface audit checks all three
- flutter_secure_storage is updated to version 10, which stores new values with AES-GCM and moves existing stored keys forward on first use

## 0.1.8 - 2026-11-29

### Added

- Account icons are matched from the name, and you can pick one or keep a letter
- A Steam card opens QR sign-in and shows how many confirmations are waiting
- Steam confirmation alerts run while the vault is unlocked and stop when it locks

## 0.1.7 - 2026-11-29

### Added

- A Steam account can scan the sign-in QR Steam shows on another device and allow or deny that login

## 0.1.6 - 2026-11-29

### Fixed

- Steam enrollment finishes the SMS step with Steam's two-factor request and the server clock
- Confirmations use the device id, the server clock, and the current confirmation request

## 0.1.5 - 2026-11-29

### Added

- Steam Guard can be enrolled from the vault, including the extra Steam code and the SMS finish
- Steam confirmations can be allowed or denied, and a dead session can be signed in again
- maFile import keeps the identity secret and still drops session cookies

### Changed

- The wordmark sits closer to the name
- Seed export leaves out the Steam identity secret and session

## 0.1.4 - 2026-11-29

### Added

- Linux and Windows keep a tray icon with show, lock, and quit

### Fixed

- PIN entry stays a normal size on desktop, web, and wide or landscape screens
- The lock screen shows when a hardware key is required, including on Android and Linux

## 0.1.3 - 2026-11-29

### Fixed

- Windows desktop release is a zip of the release build, and it compiles on current MSVC

## 0.1.2 - 2026-11-29

### Fixed

- The release SBOM includes a serial number so GitHub can attest it

## 0.1.1 - 2026-11-29

### Changed

- GHCR images are pushed as OCI layers compressed with zstd
- Smoother mark, a larger Android launcher glyph, and regenerated Android and iOS icons

### Fixed

- Linux release installs libsecret and builds on current Clang

## 0.1.0 - 2026-11-29

### Added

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
