# Vault file format

This document describes the byte layout of the Sigilbox vault container closely enough to write a compatible reader. The reference implementation is `lib/crypto/vault_codec.dart`.

## Byte layout

```
offset  size            contents
0       4               ASCII magic: 53 47 58 31 ("SGX1")
4       4               header length, unsigned 32 bit big endian
8       header length   UTF-8 JSON header
8+len   12              AES-GCM nonce for the payload
8+len+12 rest           payload ciphertext followed by the 16 byte GCM tag
```

The whole file is limited to 2 MiB. The header length must be positive and at most 1 MiB.

## Header fields

The header is a JSON object. Binary values are base64.

| field | contents |
|---|---|
| `version` | format version, currently 2. Version 1 files differ only in authentication, see below |
| `purpose` | `vault` for the on-device vault, `backup` for exported backups. Both use the same container |
| `kdf` | `argon2id` when a passphrase is set, `none` when it is not |
| `factor` | `password`, `pin`, or `none` |
| `memory` | Argon2id memory in KiB. Default for new vaults 65536 (64 MiB). Accepted range 8 to 262144 |
| `iterations` | Argon2id iterations. Default 3. Accepted range 1 to 16 |
| `parallelism` | Argon2id lanes. Default 1. Accepted range 1 to 8 |
| `salt` | 16 byte Argon2id salt, present when `kdf` is `argon2id`. Accepted size 8 to 64 bytes |
| `wrapNonce` | 12 byte nonce for the key wrap, present with a passphrase |
| `wrappedKey` | the wrapped data key: 32 bytes of ciphertext plus the 16 byte tag, 48 bytes total |
| `padSalt` | 16 random bytes, always present. Used for a dummy key derivation when there is no duress record, so unlock attempts take the same time either way |
| `duress` | optional duress record, see below |
| `hardware` | optional hardware key record: `slot` (always 2) and `challenge` (1 to 64 bytes) |

The `memory`, `iterations`, and `parallelism` fields sit at the top level of the header object, not nested.

## Encryption

Two layers of AES-256-GCM with 256 bit keys:

1. The payload layer encrypts the vault JSON (accounts, settings) with a random 32 byte data key (DEK). The nonce is the 12 bytes stored between the header and the ciphertext.
2. The wrap layer encrypts the DEK with the key encryption key (KEK). The wrap ciphertext and its tag are stored in `wrappedKey`, the nonce in `wrapNonce`.

The KEK comes from Argon2id with the header parameters, hash length 32, keyed by the passphrase and the header salt. When no passphrase is set (`kdf` is `none`), there is no wrap layer and the DEK only exists in the operating system secure store.

## Authenticated header (version 2)

Since version 2 the header is authenticated data. The AAD for both the payload and the wrap encryption is:

```
sigilbox-vault-v2|<canonical core json>
```

The canonical core is a JSON object with keys in this order: `version`, `purpose`, `kdf`, `factor`, `memory`, `iterations`, `parallelism`, `salt` (base64 or null), `hardware` (null or an object with `slot` and base64 `challenge`). Editing any of these fields makes both decryptions fail the GCM tag check. Fields outside the core (`padSalt`, `duress`, `wrapNonce`, `wrappedKey`) are not in the AAD.

Version 1 files use no AAD. They are upgraded in place after a successful unlock: the file is rewritten as version 2 with the same keys. Readers should accept both.

## Hardware factor

When a hardware key is enrolled, the Argon2id output is not used directly. It is mixed with a fresh HMAC-SHA1 response from the key (slot 2) using HKDF-SHA256: the HMAC response is the salt parameter, the info string is `sigilbox-hardware-v1`, output length 32. The response is never stored, so the passphrase alone cannot open the vault.

## Duress record

The duress record is a second wrap under a separate passphrase. Its fields are `memory`, `iterations`, `parallelism`, `salt` (8 to 64 bytes), `wrapNonce` (12 bytes), and `wrapped` (17 to 256 bytes). The plaintext is the constant ASCII string `sigilbox-duress-v1`. The AAD is:

```
sigilbox-duress-v2|<json with memory, iterations, parallelism, salt>
```

Readers also try no AAD for backward compatibility. When a passphrase matches the duress wrap instead of the main wrap, the app treats the unlock as a duress event rather than a wrong passphrase.

## Worked example

A vault with a PIN, no hardware key, no duress record:

```
magic       SGX1
header len  0x0000012C (300 bytes)
header      {"version":2,"purpose":"vault","kdf":"argon2id","factor":"pin",
             "padSalt":"<16 bytes b64>","memory":65536,"iterations":3,
             "parallelism":1,"salt":"<16 bytes b64>",
             "wrapNonce":"<12 bytes b64>","wrappedKey":"<48 bytes b64>"}
nonce       12 random bytes
box         payload ciphertext + 16 byte tag
```

## Backups and automatic backups

An exported backup is the same container with `purpose` set to `backup`. The passphrase for a backup is chosen at export time, must be at least 8 characters, and can differ from the daily PIN.

Automatic backups copy the on-device vault file as it is. They are named `sigilbox-YYYYMMDD-HHMMSS.sgx` in UTC, and they stay protected by the vault passphrase that was current when the copy was made. If you change your passphrase, older automatic backups still need the old one.

The seed export is different: plain JSON with `"kind": "sigilbox-seeds"`, not encrypted, and Steam identity secrets and sessions are left out.
