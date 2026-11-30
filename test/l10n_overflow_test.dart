import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/add_flow.dart';
import 'package:sigilbox/ui/settings_screen.dart';
import 'package:sigilbox/ui/vault_screen.dart';

import 'vault_screen_test.dart' show draftAccount;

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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    return null;
  });
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.quad4.sigilbox/guard'),
    (call) async {
      if (call.method == 'copySensitive') return true;
      return null;
    },
  );

  const locales = [
    'es',
    'fr',
    'de',
    'pt',
    'it',
    'tr',
    'zh',
    'ja',
    'ko',
    'ru',
    'ar',
  ];

  Future<VaultController> seeded() async {
    final controller = VaultController(file: MemoryVault(), keys: QuietKeys());
    expect(await controller.create(), isNull);
    for (final account in [
      draftAccount('Example', 'alice@example.com', group: 'Work'),
      draftAccount(
        'A very long issuer name for overflow testing',
        'a-very-long-account-name@example.org',
      ),
      draftAccount('Shop', 'bob', favorite: true),
    ]) {
      expect(await controller.saveAccount(account), isNull);
    }
    return controller;
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    VaultController controller,
    Widget home,
    String loc,
    Size size,
  ) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          locale: Locale(loc),
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.dark,
          builder: (context, child) => Directionality(
            textDirection: textDirectionForLocale(Locale(loc)),
            child: MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: const TextScaler.linear(1.3)),
              child: child!,
            ),
          ),
          home: home,
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  for (final loc in locales) {
    for (final size in [const Size(360, 640), const Size(1280, 800)]) {
      testWidgets('vault $loc ${size.width}x${size.height} no overflow', (
        tester,
      ) async {
        final controller = await seeded();
        addTearDown(controller.dispose);
        await pumpScreen(tester, controller, const VaultScreen(), loc, size);
        expect(tester.takeException(), isNull);
      });

      testWidgets('settings $loc ${size.width}x${size.height} no overflow', (
        tester,
      ) async {
        final controller = await seeded();
        addTearDown(controller.dispose);
        await pumpScreen(tester, controller, const SettingsScreen(), loc, size);
        expect(tester.takeException(), isNull);
      });

      testWidgets('add page $loc ${size.width}x${size.height} no overflow', (
        tester,
      ) async {
        final controller = await seeded();
        addTearDown(controller.dispose);
        await pumpScreen(
          tester,
          controller,
          const AddAccountPage(),
          loc,
          size,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
