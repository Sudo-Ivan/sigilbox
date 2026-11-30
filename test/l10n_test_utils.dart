import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/l10n/l10n.dart';

/// Wraps a test widget with the app localizations so context.l10n resolves.
Widget l10nTestApp(Widget home) {
  return MaterialApp(
    localizationsDelegates: [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );
}
