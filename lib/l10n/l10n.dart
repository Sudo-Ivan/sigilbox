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

/// Text direction for a locale. Arabic is the only RTL language here,
/// and this Flutter fork does not flip directionality automatically.
TextDirection textDirectionForLocale(Locale? locale) {
  return locale?.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
}

/// Maps a sync error enum to its localized message.
String syncErrorMessage(AppLocalizations l10n, Object error) {
  final name = error.toString().split('.').last;
  switch (name) {
    case 'notEnabled':
      return l10n.syncErrNotEnabled;
    case 'locked':
      return l10n.syncErrLocked;
    case 'noNetwork':
      return l10n.syncErrNoNetwork;
    case 'networkNotAllowed':
      return l10n.syncErrNetworkNotAllowed;
    case 'peerNotFound':
      return l10n.syncErrPeerNotFound;
    case 'peerUnreachable':
      return l10n.syncErrPeerUnreachable;
    case 'authFailed':
      return l10n.syncErrAuthFailed;
    case 'versionMismatch':
      return l10n.syncErrVersionMismatch;
    case 'timeout':
      return l10n.syncErrTimeout;
    case 'tooLarge':
      return l10n.syncErrTooLarge;
    case 'mergeNeedsConfirm':
      return l10n.syncErrMergeNeedsConfirm;
    case 'pairingExpired':
      return l10n.syncErrPairingExpired;
    case 'pairingFailed':
      return l10n.syncErrPairingFailed;
    case 'cancelled':
      return l10n.syncErrCancelled;
    case 'internal':
      return l10n.syncErrInternal;
  }
  return l10n.syncErrInternal;
}
