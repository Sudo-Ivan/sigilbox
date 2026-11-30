import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/lock_screen.dart';
import 'package:sigilbox/ui/setup_screen.dart';

// Pseudo-localization proxy: the generated localizations cannot be subclassed
// cheaply (440 concrete getters), so expansion pressure is applied with
// textScale 1.3, which stresses the same layout paths. Screens must not throw
// layout exceptions at both phone and desktop sizes.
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

Future<void> pumpScaled(
  WidgetTester tester,
  Widget screen,
  VaultController controller, {
  Size size = const Size(360, 640),
  double scale = 1.3,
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
              .copyWith(textScaler: TextScaler.linear(scale)),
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  Future<VaultController> lockedController(WidgetTester tester) async {
    VaultController? controller;
    await tester.runAsync(() async {
      controller = VaultController(file: MemoryVault(), keys: QuietKeys());
      await controller!.create(passphrase: '246810', factor: 'pin');
      controller!.lock();
    });
    addTearDown(controller!.dispose);
    return controller!;
  }

  for (final size in [const Size(360, 640), const Size(1280, 800)]) {
    testWidgets('lock screen at $size textScale 1.3', (tester) async {
      final controller = await lockedController(tester);
      await pumpScaled(tester, const LockScreen(), controller, size: size);
      expect(tester.takeException(), isNull);
    });

    testWidgets('setup screen at $size textScale 1.3', (tester) async {
      final controller = await lockedController(tester);
      await pumpScaled(tester, const SetupScreen(), controller, size: size);
      expect(tester.takeException(), isNull);
    });
  }
}
