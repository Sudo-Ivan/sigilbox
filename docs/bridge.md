# Browser bridge

The bridge lets the Sigilbox browser extension fill one time codes into web pages. It is opt-in and off by default. The reference implementation is `lib/bridge/`.

## What the extension does

It shows the accounts you linked to a site, fills the current code into code fields on the page, and copies codes to the clipboard on demand. It can pair with the app over a QR scan or pasted link.

## What it does not do

- It never sees your vault. Secrets stay in the app. The extension receives one code at a time, after the app's policy allows it
- It cannot add, edit, or delete accounts
- It cannot pair other browsers or change settings
- It cannot read Steam tokens. Steam codes are filled like any other account, one at a time

## Transports

Three ways for the extension to reach the app, chosen in the app's bridge settings:

- Local: a websocket server on 127.0.0.1, port 47892 by default. Both on the same machine
- LAN: the same server bound to the local network interface, for a browser on another device in your network
- Relay: both sides connect out to a relay server and meet in a room. Works across networks, at the cost of trusting the relay with metadata (below)

In every case the traffic is end to end encrypted with the same handshake as device sync: ephemeral X25519, HKDF-SHA256 session keys, AES-256-GCM frames, pinned Ed25519 identities after pairing.

## Pairing

The app shows six words and a QR code. In the extension, scan the QR or paste the pairing link. Both sides show a four digit number. Compare them, confirm in the app, and pick which accounts to link and the comfort level. The pairing code works once and expires.

## Comfort levels

The exact semantics from `lib/bridge/bridge_policy.dart`:

- `ask`: every code fill prompts in the app. You approve or deny each one
- `active`: fills go through without a prompt while the app is in the foreground and unlocked. When the app is in the background, fills are denied
- `unlocked`: fills go through whenever the vault is unlocked, even with the app in the background. This is the convenient and the risky one: any linked site can get its code at any time while the vault is open. A code for a linked account is only useful for that account, but a phishing page on the real domain (XSS, malicious browser extension) can read it after the fill, same as if you typed it

Independent of the comfort level:

- Fills are denied when the vault is locked
- HOTP fills always prompt, because filling a counter code burns it
- Requests are rate limited to 5 per minute per paired browser
- Plain HTTP pages are only served on localhost. Everywhere else requires HTTPS

## Domain linking and phishing resistance

Each account can be linked to one or more domains. A fill is only served when the page's host matches a linked domain exactly or as a subdomain. The match never goes the other way: linking `example.com` serves `login.example.com` but linking `login.example.com` does not serve `example.com`.

Internationalized domain names are compared in punycode form, and the prompt warns when a host contains non-ASCII characters, because mixed-script lookalike domains are a classic phishing trick.

The sites where filling happens are the ones you linked. The phishing resistance comes from the match: a page at `examp1e.com` does not match `example.com`, so it gets nothing.

## Audit list

The bridge settings keep the last 20 events: pairings, links, served fills, and denials with their reasons. Check it when something fills unexpectedly.

## The relay trust statement

The relay is a blind pipe. It sees ciphertext, message sizes, timing, and room ids. It never sees plaintext, because the handshake keys are derived on both ends and never pass through it. A hostile relay can drop or delay traffic but cannot read it and cannot pair with your app. Room access is first come first served: the first socket waits, the second connects the pipe, a third is rejected.

Self hosting removes the metadata question. See [relay/README.md](../relay/README.md) for how to run it. It is a small Node.js server with a compose file.

## Installing the extension

Releases ship two unsigned zips, `sigilbox-bridge-chrome.zip` and `sigilbox-bridge-firefox.zip`.

Chrome or Chromium:

1. Unzip `sigilbox-bridge-chrome.zip` into a folder you keep
2. Open `chrome://extensions`, turn on developer mode
3. Choose "Load unpacked" and pick the folder

Firefox:

1. Open `about:debugging#/runtime/this-firefox`
2. Choose "Load Temporary Add-on" and pick any file inside the unzipped `sigilbox-bridge-firefox.zip` folder, or the zip itself

The temporary install disappears when Firefox restarts. Signed builds are not currently published, so a permanent Firefox install is not available from the release. That is the honest state of it.

## Building from source

```sh
cd extension
corepack enable
pnpm install --frozen-lockfile
pnpm test
pnpm run lint
pnpm run typecheck
pnpm run package
```

`pnpm run package` writes `dist/chrome`, `dist/firefox`, and the two zips. `pnpm run smoke` launches headless Chromium with the built extension and captures screenshots of the popup and options pages for review.
