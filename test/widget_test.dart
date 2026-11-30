import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/disguise.dart';
import 'package:sigilbox/ui/setup_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

void main() {
  testWidgets('calculator adds and a digit token can unlock', (tester) async {
    String? secret;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: CalculatorView(
          acceptSecret: true,
          onSecret: (value) async {
            secret = value;
            return value == '1234';
          },
        ),
      ),
    );
    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('3'));
    await tester.tap(find.text('='));
    await tester.pump();
    expect(find.text('15'), findsOneWidget);
    expect(secret, isNull);

    await tester.tap(find.text('C'));
    await tester.pump();
    for (final digit in ['1', '2', '3', '4']) {
      await tester.tap(find.text(digit));
    }
    await tester.tap(find.text('='));
    await tester.pump();
    expect(secret, '1234');
  });

  testWidgets('calendar shows the current month', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: CalendarView(acceptSecret: false),
      ),
    );
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.text('No events', skipOffstage: false), findsOneWidget);
  });

  testWidgets('onboarding walks to the lock step and can step back', (
    tester,
  ) async {
    await tester.pumpWidget(_setupApp());
    expect(find.text('Codes stay here'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Add an account your way'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('The vault is sealed'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(find.text('Choose a lock'), findsOneWidget);
    expect(find.text('PIN'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pump();
    expect(find.text('The vault is sealed'), findsOneWidget);
  });

  testWidgets('set a lock skips the intro', (tester) async {
    await tester.pumpWidget(_setupApp());
    await tester.tap(find.text('Set a lock'));
    await tester.pump();
    expect(find.text('Choose a lock'), findsOneWidget);
    expect(find.text('Codes stay here'), findsNothing);
  });

  testWidgets('restore opens on the lock step', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 2200));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(_setupApp(restore: true));
    expect(find.text('Start again'), findsOneWidget);
    expect(find.text('Import a backup or export'), findsOneWidget);
    expect(find.text('Skip for now'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

Widget _setupApp({bool restore = false}) {
  return ChangeNotifierProvider(
    create: (_) => VaultController(),
    child: MaterialApp(
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: SetupScreen(restore: restore),
    ),
  );
}
