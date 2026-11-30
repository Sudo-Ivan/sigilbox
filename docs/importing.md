# Importing accounts

The importer lives in Settings under Import, and as Import a file in the add menu. It reads files exported from other authenticator apps. What is preserved: the account name, issuer, secret, algorithm, digit count, period, and counter for HOTP. Groups and notes are carried when the format has them. What is not preserved: icons are re-picked from the name, and anything app specific that has no meaning in Sigilbox.

Password-protected exports ask for the export password during import.

## The formats

- Sigilbox backups and seed files. Encrypted backups need the passphrase they were made with. Seed files are plain JSON
- Aegis, plain and encrypted. In Aegis: Settings, Import and export, Export. Choose JSON, keep encryption on or off
- andOTP, plain and encrypted. In andOTP: the backup option in the menu, choose a password if you want the encrypted form
- 2FAS, plain and encrypted. In 2FAS: Settings, Backup, export to a file
- Stratum (Authenticator Pro), plain and encrypted. In Stratum: the backup or export option in settings
- Proton Authenticator, plain and encrypted. In Proton Authenticator: the export option in settings
- Bitwarden JSON, plain and password protected. In the Bitwarden web vault: Settings, Export vault, file type JSON or the password protected variant
- FreeOTP+ JSON. In FreeOTP+: the export option in the menu
- Raivo JSON. In Raivo: Settings, Export
- Google Authenticator migration links. Google Authenticator exports accounts as a QR code meant for its own transfer feature. Scan that QR with the Sigilbox scanner, or import a screenshot of it as a QR image. Large exports produce several QR codes, scan or import each one
- Steam maFiles. The `maFile` produced when Steam Guard is set up by other tooling. Imports the shared secret, identity secret, account name, Steam ID, device id, and revocation code. Session cookies are not imported
- otpauth links and plain text lists. The `otpauth://` links used by ente Auth, WinAuth, and others, one per line, pasted or in a text file. A link looks like this:

  ```
  otpauth://totp/GitHub:ivan?secret=JBSWY3DPEHPK3PXP&issuer=GitHub
  ```

- QR code images. A screenshot or photo of a setup QR code, imported as an image file

## Limits

- At most 2000 accounts per import. Files claiming more are rejected rather than truncated silently
- QR images are limited to 20 MiB
- Digit counts, periods, and field sizes are clamped to sane ranges, so a malformed file cannot break code generation
- Encrypted backups with hostile Argon2 parameters (absurd memory sizes or out-of-range salt and key lengths) are rejected before any work happens

## After importing

Check a few codes against the old app before you delete anything there. Codes are deterministic, so a correct import produces the same six digits at the same time.
