import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/ui/disguise.dart';

void main() {
  testWidgets('calculator adds and a digit token can unlock', (tester) async {
    String? secret;
    await tester.pumpWidget(
      MaterialApp(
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
    await tester.pumpWidget(const MaterialApp(home: CalendarView(acceptSecret: false)));
    expect(find.byIcon(Icons.search), findsOneWidget);
    expect(find.text('No events', skipOffstage: false), findsOneWidget);
  });
}
