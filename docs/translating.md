# Translating Sigilbox

The app is translated into English, Spanish, French, German, Portuguese, Italian, Russian, Simplified Chinese, Japanese, Korean, Arabic, and Turkish. The translations were machine-assisted and native review is welcome. If a string reads wrong in your language, it probably is wrong, and a fix is appreciated.

## How it works

Translations live in `lib/l10n/app_<lang>.arb` files, one per language. The English file `app_en.arb` is the template and the only one with `@key` metadata descriptions. The workflow is to edit the ARB files, regenerate the Dart localizations, check the structure, and run the tests:

```sh
sh tool/gen_l10n.sh
python3 tool/l10n_check.py
flutter test
```

`tool/l10n_check.py` enforces: every language has exactly the English keys, no empty values, placeholder sets identical to English, and the right CLDR plural categories per language. For languages already translated it also errors on strings identical to English, except keys listed in `tool/l10n_allow.txt` (brand names, pure format strings, and a few genuinely identical words).

## Adding a language

1. Copy `lib/l10n/app_en.arb` to `app_<code>.arb` and set `@@locale` to the language code
2. Add the locale to the supported list in `lib/l10n/l10n.dart` (follow the existing entries)
3. Translate every value. Keep every `{placeholder}` exactly as it is, including the braces
4. For plural keys, keep the ICU structure and use the plural categories your language needs. Russian needs one, few, many, other. Arabic needs all six. Chinese, Japanese, and Korean use only other
5. Add the language code to `TRANSLATED_LANGS` in `tool/l10n_check.py`
6. Extend `test/l10n_locales_test.dart` with the new locale
7. Regenerate, run the checker, run the tests

Android launcher labels, the Linux desktop file, and iOS permission texts have their own per-language files. Follow the existing translations under `android/app/src/main/res/values-<lang>/`, `packaging/linux/dev.quad4.sigilbox.desktop`, and `ios/Runner/<lang>.lproj/`.

## Improving a translation

Edit the ARB file, regenerate, and open a pull request. Read the `@key` description in the English file for context before changing a string. Buttons should stay short. The typed confirmation words EXPORT, ERASE, and WIPE stay in English ASCII because the confirmation logic compares against those exact words.

## Placeholders and plurals

A plural string from `app_en.arb`:

```json
"accountsCount": "{count, plural, one{# account} other{# accounts}}",
"@accountsCount": {
  "description": "Title of the import confirmation dialog, the number of accounts found in the file",
  "placeholders": {
    "count": { "type": "int" }
  }
}
```

The same key in `app_ru.arb`. Russian needs more plural categories, and the placeholder stays as it is:

```json
"accountsCount": "{count, plural, one{# аккаунт} few{# аккаунта} many{# аккаунтов} other{# аккаунта}}",
```

## Rules that bite

- Every `{placeholder}` in the English string must appear in the translation, no more and no fewer
- Brand and technical names stay untranslated: Sigilbox, Steam Guard, Argon2, TOTP, HOTP, YubiKey, QR, PIN
- Plural categories are checked. A Russian translation with only `other` fails the checker because the forms would be wrong for 1, 2, and 5

## Right to left

Arabic is a right-to-left language and the app mirrors the layout for it. The direction comes from a wrapper in the app root keyed on the locale, because the Flutter fork in use does not flip directionality on its own. Noto Sans Arabic is bundled as a fallback font so Arabic renders on every platform. If you add another RTL language, the same machinery applies automatically, but check that the bundled fonts cover the script.
