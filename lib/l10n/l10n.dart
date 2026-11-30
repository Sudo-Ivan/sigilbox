import 'package:flutter/widgets.dart';
import 'package:sigilbox/l10n/gen/app_localizations.dart';

export 'package:sigilbox/l10n/gen/app_localizations.dart';
export 'package:sigilbox/l10n/gen/app_localizations_en.dart'
    show AppLocalizationsEn;

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The twelve languages the app ships in. Tag null means follow the system.
const supportedLanguageTags = <String?>[
  null,
  'en',
  'es',
  'fr',
  'de',
  'pt',
  'it',
  'ru',
  'zh',
  'ja',
  'ko',
  'ar',
  'tr',
];

const languageNativeNames = <String, String>{
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'de': 'Deutsch',
  'pt': 'Português',
  'it': 'Italiano',
  'ru': 'Русский',
  'zh': '中文 (简体)',
  'ja': '日本語',
  'ko': '한국어',
  'ar': 'العربية',
  'tr': 'Türkçe',
};

Locale? localeFromTag(String? tag) {
  if (tag == null) return null;
  return Locale(tag);
}
