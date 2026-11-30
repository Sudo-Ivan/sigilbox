import 'package:flutter/material.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;

/// Wraps a test widget with the app localizations so context.l10n resolves.
Widget l10nTestApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}
