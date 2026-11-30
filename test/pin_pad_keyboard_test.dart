import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/lock_screen.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/setup_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

class MemoryVault implements VaultFile {
  Uint8List? bytes;
  @override
  Future<void> delete() async {
    bytes = null;
  }

  @override
  Future<bool> exists() async => bytes != null;
  @override
  Future<Uint8List?> read() async =>
      bytes == null ? null : Uint8List.fromList(bytes!);
  @override
  Future<void> write(Uint8List v) async {
    bytes = Uint8List.fromList(v);
  }
}

class QuietKeys extends SecureKeys {
  QuietKeys() : super(storage: const FlutterSecureStorage());
  @override
  Future<void> deleteAll() async {}
  @override
  Future<void> deleteBio() async {}
  @override
  Future<void> deleteDek() async {}
  @override
  Future<Uint8List?> readBio() async => null;
  @override
  Future<Uint8List?> readDek() async => null;
  @override
  Future<void> writeBio(Uint8List dek) async {}
  @override
  Future<void> writeDek(Uint8List dek) async {}
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen,
  VaultController controller,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.dark,
        home: screen,
      ),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> waitRealAsync(WidgetTester tester, {int rounds = 20}) async {
  for (var round = 0; round < rounds; round++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> typeKeys(
  WidgetTester tester,
  List<LogicalKeyboardKey> keys,
) async {
  for (final key in keys) {
    await tester.sendKeyEvent(key);
    await tester.pump(const Duration(milliseconds: 60));
  }
}

int pinLength(WidgetTester tester) =>
    tester.widget<PinDots>(find.byType(PinDots)).length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  Future<VaultController> lockedPinController(WidgetTester tester) async {
    VaultController? controller;
    await tester.runAsync(() async {
      controller = VaultController(file: MemoryVault(), keys: QuietKeys());
      await controller!.create(passphrase: '246810', factor: 'pin');
      controller!.lock();
    });
    addTearDown(controller!.dispose);
    return controller!;
  }

  group('pin pad keyboard on lock screen', () {
    testWidgets('digits 0-9 type digits', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit6,
      ]);
      expect(pinLength(tester), 3);
    });

    testWidgets('numpad digits type digits', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.numpad1,
        LogicalKeyboardKey.numpad5,
      ]);
      expect(pinLength(tester), 2);
    });

    testWidgets('backspace removes the last digit', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
      ]);
      expect(pinLength(tester), 2);
      await typeKeys(tester, [LogicalKeyboardKey.backspace]);
      expect(pinLength(tester), 1);
      await typeKeys(tester, [LogicalKeyboardKey.delete]);
      expect(pinLength(tester), 0);
    });

    testWidgets('escape clears the whole pin', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
      ]);
      expect(pinLength(tester), 3);
      await typeKeys(tester, [LogicalKeyboardKey.escape]);
      expect(pinLength(tester), 0);
    });

    testWidgets('enter submits the pin and unlocks', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit6,
        LogicalKeyboardKey.digit8,
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.enter,
      ]);
      await waitRealAsync(tester);
      expect(controller.session, Session.unlocked);
    });

    testWidgets('numpad enter submits', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit6,
        LogicalKeyboardKey.digit8,
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.numpadEnter,
      ]);
      await waitRealAsync(tester);
      expect(controller.session, Session.unlocked);
    });

    testWidgets('typing keeps working after a failed attempt', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.digit0,
        LogicalKeyboardKey.enter,
      ]);
      await waitRealAsync(tester);
      expect(controller.session, isNot(Session.unlocked));
      expect(find.text('Passphrase did not match'), findsOneWidget);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit4,
      ]);
      expect(pinLength(tester), 2);
    });

    testWidgets('paste of digits fills the pin', (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          return {'text': '246 810'};
        }
        return null;
      });
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      // simulate control already held when V arrives
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(milliseconds: 200));
      expect(pinLength(tester), 6);
    });

    testWidgets('paste of non-digit text is ignored', (tester) async {
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.getData') {
          return {'text': 'abc1de2'};
        }
        return null;
      });
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyV);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump(const Duration(milliseconds: 200));
      expect(pinLength(tester), 2, reason: 'non-digits are stripped');
    });

    testWidgets('input is ignored while the pad is disabled', (tester) async {
      var digits = '';
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          home: Scaffold(
            body: PinPad(
              enabled: false,
              onDigit: (digit) => digits += digit,
              onBackspace: () {},
              onSubmit: () {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
      await tester.pump(const Duration(milliseconds: 60));
      expect(digits, isEmpty);
    });

    testWidgets('on-screen tap still works alongside keyboard', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      await tester.tap(find.text('2').last);
      await tester.pump(const Duration(milliseconds: 60));
      await typeKeys(tester, [LogicalKeyboardKey.digit4]);
      expect(pinLength(tester), 2);
    });
  });

  group('pin pad keyboard on setup screen', () {
    testWidgets('keyboard entry works during setup pin choice', (tester) async {
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await pumpScreen(tester, const SetupScreen(restore: true), controller);
      expect(find.byType(PinPad), findsOneWidget);
      await typeKeys(tester, [
        LogicalKeyboardKey.digit1,
        LogicalKeyboardKey.digit2,
        LogicalKeyboardKey.digit3,
        LogicalKeyboardKey.digit4,
        LogicalKeyboardKey.digit5,
        LogicalKeyboardKey.digit6,
        LogicalKeyboardKey.enter,
      ]);
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(pinLength(tester), 0, reason: 'first pin accepted, confirm empty');
    });
  });
}
