# Architecture

This is a map of the Dart code for people changing it. For the security design see [SECURITY.md](../SECURITY.md) and [threat-model.md](threat-model.md).

## Layers

- `lib/crypto`: OTP, Base32, the vault codec (Argon2id, AES-GCM, header authentication). Pure functions, no Flutter.
- `lib/models`: account and settings data classes.
- `lib/services`: platform access behind stubs. Each service has an `_io` and a `_stub` file chosen by conditional import, so the web build never sees `dart:io`.
- `lib/state`: the app state. `VaultController` is the only object the UI talks to for the vault.
- `lib/sync`, `lib/bridge`: the two network features, both off by default. Each has a service, a model, a transport and a policy or channel layer.
- `lib/import`: readers for other apps' exports.
- `lib/steam`: Steam Guard enrollment, confirmations and QR login.
- `lib/ui`: screens and widgets. Dialogs go through `lib/ui/widgets/app_dialog.dart`. The app has no bottom sheets.
- `lib/l10n`: ARB files and the generated localizations.

## VaultController

`lib/state/vault_controller.dart` owns the session, the unlock paths, account edits and the write to disk. Concerns that can stand alone live in their own classes:

| File | Owns |
| --- | --- |
| `code_ticker.dart` | The current code per account and the one second clock |
| `unlock_throttle.dart` | Failed unlock count and the growing lockout delay |
| `settings_store.dart` | Reading and writing `AppSettings` in shared preferences |
| `biometric_gate.dart` | The biometric prompt and its timeout |
| `steam_confirm_watcher.dart` | Polling Steam for waiting confirmations and the alert |
| `vault_bridge_host.dart` | What the browser bridge may ask of the controller |
| `lib/util/serial_queue.dart` | One vault write at a time, in order |

Two files are `part` files of the controller because they need its private state: `vault_controller_security.dart` (passphrase, hardware key, duress PIN, erase) and `vault_controller_data.dart` (import, export, backup, copy). They are extensions, so call sites use the same method names as before.

## Services and parts

The same pattern repeats where a class is large and tightly coupled:

- `sync_service.dart` with `sync_pairing.dart` (pairing flow) and `sync_types.dart` (status and handle types, re-exported by the service).
- `bridge_service.dart` with `bridge_pairing.dart`, `bridge_session.dart` (one browser connection) and `bridge_types.dart`.
- `settings_screen.dart` with `settings_actions.dart` and `settings_backup.dart`.
- `importers.dart` with `importers_entries.dart` (per-app entry readers), `importers_uri.dart` (otpauth and migration links) and `importers_encrypted.dart` (encrypted backups).

A `part` file shares the private names of its parent, so moving code into one needs no renames. A standalone file is the better choice when the code has its own state and a small interface, which is why the pieces in the table above are classes.

`lib/util/coalescing_runner.dart` serializes the sync and bridge "re-evaluate what should be running" step. Calls that arrive during a run share the next run.

## Timers and battery

Nothing runs in the background while the vault is locked, and sync and the bridge only run when you turn them on. While the vault is unlocked, these timers exist:

| Timer | Visible | App hidden |
| --- | --- | --- |
| Code clock (`CodeTicker`) | every second | stopped |
| Steam confirmation poll | every 30 seconds | every 2 minutes |
| Network probe, only with sync or the bridge on | every 5 seconds | every 30 seconds |
| Sync beacons, only while sync runs | every 5 seconds | sync is paused |

`VaultController.setVisible` switches them. `main.dart` calls it with false for the paused and hidden lifecycle states and true otherwise, so a window that only lost focus keeps its codes updating. The browser extension closes its connection after 2 minutes without use and reconnects on the next fill, so it stops waking the browser worker and the app with keepalive pings. Auto lock stops all of it.

## Tests

`flutter test` runs everything in `test/`. A few things to know:

- `test/l10n_guard_test.dart` fails on English string literals in user-facing positions. Put new text in `lib/l10n/app_en.arb`, add every language, then run `sh tool/gen_l10n.sh` and `python3 tool/l10n_check.py`.
- The bridge interop tests talk to the built extension in `extension/dist/node/interop.mjs` and the relay in `relay/`. Build both first:

  ```sh
  (cd extension && pnpm install --frozen-lockfile && node build.mjs)
  (cd relay && npm ci)
  ```

- Web-only behavior is covered by `flutter test --platform chrome` on the files listed in the CI workflow.
- `flutter analyze` must stay clean. CI fails on infos too.
