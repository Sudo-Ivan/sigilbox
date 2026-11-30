# Sigilbox bridge extension

Browser extension that fills one time codes from Sigilbox into web pages. The vault and the secrets stay in the app. The extension receives one code at a time after the app's policy allows it. TypeScript, built with esbuild, no framework.

## Install

Releases ship unsigned zips. In Chrome or Chromium, unzip `sigilbox-bridge-chrome.zip`, open `chrome://extensions`, turn on developer mode, and load the unpacked folder. In Firefox, open `about:debugging#/runtime/this-firefox` and load it as a temporary add-on. Temporary means it disappears when Firefox restarts. Signed builds are not currently published.

More detail, and how the bridge on the app side works, is in [docs/bridge.md](../docs/bridge.md).

## Pair

1. In the Sigilbox app, open the browser extension settings and start pairing. The app shows six words and a QR code
2. In the extension popup, scan the QR or paste the pairing link
3. Both sides show a four digit number. Confirm in the app that they match
4. Link accounts to domains in the app and pick a comfort level

## Use

On a linked site, click the extension icon. The popup shows the accounts linked to that domain. Fill puts the current code into the page's code field, copy puts it on the clipboard. Whether a fill needs approval in the app depends on the comfort level. A fill button can also appear next to code fields on pages, configurable in the extension options.

The identity key can be protected with a passcode, opt-in, in the options page. The key itself does not change when protection is added or removed, so pairing survives both directions. Wrong passcodes lock out after 5 failures for 30 seconds.

## Permissions

- `storage`: keeps the pairing state and the wrapped identity key in the browser
- `activeTab` and `scripting`: fills the code into the page you are looking at when you ask
- `optional_host_permissions` for `<all_urls>`: the content script that finds code fields needs page access. It is optional and the extension asks only where needed

The extension talks to the app over a websocket on your machine or network, or through a relay. All traffic is end to end encrypted. The extension never contacts any server of its own.

## Build and test

```sh
corepack enable
pnpm install --frozen-lockfile
pnpm test
pnpm run lint
pnpm run typecheck
pnpm run package
```

`pnpm run package` writes `dist/chrome`, `dist/firefox`, `dist/node/interop.mjs`, and the two zips. `pnpm run build` builds without packaging. `pnpm run build:chrome` and `pnpm run build:firefox` build one target.

`pnpm run smoke` launches headless Chromium with the built extension, finds the extension id from its service worker, and captures screenshots of the popup and options pages into `/tmp/ext_review` or a directory you pass. Use it after changing the popup or options styling.

## Security notes

The pairing secret never passes through the relay or the network in the clear. After pairing, the extension pins the app's identity key. Fills are per-account and per-domain, decided by the app, so a compromised extension host page cannot enumerate your accounts or pull codes for sites you never linked. The passcode protects the identity key at rest with PBKDF2-SHA256 at 600000 iterations and AES-GCM. It does not protect codes in flight, those are already protected by the session encryption.

## Translations

The extension follows the browser language. Strings live in `_locales/<lang>/messages.json`. The test suite checks that every locale has exactly the English keys and that no untranslated English strings remain outside the allowlist.
