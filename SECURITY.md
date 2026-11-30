# Security policy

## Supported versions

Only the latest release is supported. Fixes ship in the next release and are not backported.

## Reporting a vulnerability

Use GitHub private vulnerability reporting on the [sigilbox repository](https://github.com/Sudo-Ivan/sigilbox): open the Security tab and choose "Report a vulnerability". You can also email ivan@quad4.io.

Include:

- The version and platform you tested
- Steps to reproduce, or a proof of concept
- What an attacker gains
- Whether the vault file, a device, or the network is in the attacker's hands

Expect an acknowledgement within 7 days. The fix timeline depends on severity. Disclosure is coordinated: a fix ships first, then the report goes public. You are credited in the release notes unless you decline.

## Scope

In scope:

- The Sigilbox app on every platform it ships for
- The browser extension
- The relay server in this repository
- Release artifacts and the release pipeline

Out of scope:

- A stolen device that is already unlocked
- A compromised operating system or a rooted device. The app cannot defend against the platform it runs on
- Weak user passphrases. A short PIN on a copied vault file can be brute forced offline, and the app says so when you pick one
- Third-party services, including Steam. Their protocols are used as documented by their behavior, and their servers are outside this project's control

## Security design

The short version: account secrets live in a vault sealed with AES-256-GCM, the data key is wrapped with Argon2id when a passphrase is set, and the Linux build sandboxes itself with Landlock. The full picture is in [docs/threat-model.md](docs/threat-model.md) and the container format is in [docs/vault-format.md](docs/vault-format.md).

## Verifying a release

Every release ships:

- `SHA256SUMS`, with the SHA-256 of every file. The same sums are printed in the release notes
- `signing-cert.txt`, the SHA-256 of the Android signing certificate. Obtainium and App Verifier use it to check updates
- A CycloneDX SBOM (`sigilbox.cdx.json`) and an OpenVEX document (`sigilbox.openvex.json`)
- GitHub build provenance attestations and SBOM attestations on the release artifacts

Check the sums and an attestation like this:

```sh
sha256sum -c --ignore-missing SHA256SUMS
gh attestation verify <downloaded file> --repo Sudo-Ivan/sigilbox
```

The Android signing certificate is the upload key. Release builds fail without it, so a release APK is always signed by that key.

## Known limits

- The project has not had an independent security audit
- Biometric unlock is bound to the Android Keystore only on Android. On other platforms biometric unlock stores the data key in the operating system secure store
- Short PINs can be guessed offline from a copied vault file. Argon2id slows guessing but does not stop it against a weak secret
- The bridge comfort level "unlocked" fills codes whenever the vault is unlocked, with no per-fill confirmation. Read [docs/bridge.md](docs/bridge.md) before choosing it
