import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/otp.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/lock_screen.dart';
import 'package:sigilbox/ui/pin_pad.dart';
import 'package:sigilbox/ui/settings_screen.dart';
import 'package:sigilbox/ui/setup_screen.dart';
import 'package:sigilbox/ui/widgets/sigil_art.dart';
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
  VaultController controller, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
}) async {
  tester.view.physicalSize = size;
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
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('countdown ring math', () {
    double progress(int unix, int period) =>
        remainingSeconds(unix, period) / period;

    test('arc is mostly full early in the period', () {
      // one second into a 30 s window: 29 s left
      final unix = 30 * 1000 + 1;
      expect(progress(unix, 30), closeTo(0.9667, 0.001));
    });

    test('arc is half way through the period', () {
      final unix = 30 * 1000 + 15;
      expect(progress(unix, 30), closeTo(0.5, 0.001));
    });

    test('arc is small and urgent in the last five seconds', () {
      final unix = 30 * 1000 + 26;
      final left = remainingSeconds(unix, 30);
      expect(left, 4);
      expect(progress(unix, 30), closeTo(0.1333, 0.001));
      expect(left <= 5, isTrue, reason: 'urgent red rule');
    });

    test('a fresh window starts full', () {
      final unix = 30 * 1000;
      expect(remainingSeconds(unix, 30), 30);
    });
  });

  group('lock screen', () {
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

    Future<void> tapPin(WidgetTester tester, String pin) async {
      for (final digit in pin.split('')) {
        await tester.tap(find.text(digit).last);
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.tap(find.text('OK'));
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('pin pad unlocks with the right PIN', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      expect(find.byType(PinPad), findsOneWidget);
      await tapPin(tester, '246810');
      await waitRealAsync(tester);
      expect(controller.session, Session.unlocked);
    });

    testWidgets('wrong PIN shows an error and bumps the shake tick', (
      tester,
    ) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(tester, const LockScreen(), controller);
      final before = tester.widget<PinDots>(find.byType(PinDots)).shakeTick;
      await tapPin(tester, '000000');
      await waitRealAsync(tester);
      expect(find.text('Passphrase did not match'), findsOneWidget);
      expect(controller.session, isNot(Session.unlocked));
      final after = tester.widget<PinDots>(find.byType(PinDots)).shakeTick;
      expect(after, greaterThan(before));
    });

    testWidgets('no overflow at text scale 1.5 on small phone', (tester) async {
      final controller = await lockedPinController(tester);
      await pumpScreen(
        tester,
        const LockScreen(),
        controller,
        size: const Size(360, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('setup screen', () {
    testWidgets('first step shows the sigil art hero', (tester) async {
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await pumpScreen(tester, const SetupScreen(), controller);
      expect(find.byType(SigilArt), findsOneWidget);
      expect(find.text('Codes stay here'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at text scale 1.5 on small phone', (tester) async {
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await pumpScreen(
        tester,
        const SetupScreen(),
        controller,
        size: const Size(360, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('settings screen', () {
    Future<VaultController> openController(WidgetTester tester) async {
      VaultController? controller;
      await tester.runAsync(() async {
        controller = VaultController(file: MemoryVault(), keys: QuietKeys());
        await controller!.create();
      });
      addTearDown(controller!.dispose);
      return controller!;
    }

    testWidgets('sections render as cards with the danger card at the bottom', (
      tester,
    ) async {
      final controller = await openController(tester);
      await pumpScreen(
        tester,
        const SettingsScreen(),
        controller,
        size: const Size(390, 3100),
      );
      for (final title in [
        'Lock',
        'Display',
        'Clipboard',
        'Backup and import',
        'Sync',
        'Browser extension',
        'Disguise',
        'Security',
        'About',
      ]) {
        expect(find.text(title), findsAtLeastNWidgets(1), reason: title);
      }
      expect(find.text('Erase vault'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('auto lock picker opens a dialog and persists the choice', (
      tester,
    ) async {
      final controller = await openController(tester);
      await pumpScreen(tester, const SettingsScreen(), controller);
      await tester.tap(find.text('Auto lock'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      final target = AutoLock.values.firstWhere(
        (value) => value != controller.settings.autoLock,
      );
      await tester.tap(find.text(autoLockLabel(AppLocalizationsEn(), target)));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(controller.settings.autoLock, target);
      expect(find.byType(Dialog), findsNothing);
    });

    testWidgets('sort picker opens a dialog on desktop too', (tester) async {
      final controller = await openController(tester);
      await pumpScreen(
        tester,
        const SettingsScreen(),
        controller,
        size: const Size(1280, 800),
      );
      await tester.tap(find.text('Sort'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at text scale 1.5 on small phone', (tester) async {
      final controller = await openController(tester);
      await pumpScreen(
        tester,
        const SettingsScreen(),
        controller,
        size: const Size(360, 640),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('no overflow at text scale 1.5 on desktop', (tester) async {
      final controller = await openController(tester);
      await pumpScreen(
        tester,
        const SettingsScreen(),
        controller,
        size: const Size(1280, 800),
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
