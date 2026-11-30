import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/services/auto_backup.dart';
import 'package:sigilbox/services/backup_sink.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/settings_screen.dart';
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

class FakeSink extends BackupSink {
  final files = <String, Uint8List>{};
  int pickCount = 0;

  @override
  bool get supported => true;
  @override
  Future<PickedFolder?> pickFolder() async {
    pickCount += 1;
    return const PickedFolder(ref: '/backups', displayName: 'backups');
  }

  @override
  Future<void> write(String folder, String fileName, Uint8List bytes) async {
    files['$folder/$fileName'] = Uint8List.fromList(bytes);
  }

  @override
  Future<Uint8List> read(String folder, BackupEntry entry) async {
    return files[entry.ref]!;
  }

  @override
  Future<List<BackupEntry>> list(String folder) async {
    return [
      for (final key in files.keys)
        if (key.startsWith('$folder/'))
          BackupEntry(name: key.substring(folder.length + 1), ref: key),
    ];
  }

  @override
  Future<void> delete(String folder, BackupEntry entry) async {
    files.remove(entry.ref);
  }

  @override
  Future<void> check(String folder) async {}
}

Future<void> pumpSettings(
  WidgetTester tester,
  VaultController controller,
) async {
  tester.view.physicalSize = const Size(800, 1200);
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
        home: const SettingsScreen(),
      ),
    ),
  );
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<VaultController> controllerWith({
    String? passphrase,
    FakeSink? sink,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final backup = AutoBackup(
      sink: sink ?? FakeSink(),
      prefs: prefs,
      readVaultBytes: () async => null,
    );
    final controller = VaultController(file: MemoryVault(), keys: QuietKeys());
    controller.backupOverride = backup;
    return controller;
  }

  testWidgets('no-passphrase vaults are told to set one first', (tester) async {
    final controller = await controllerWith();
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.create(passphrase: '', factor: 'none');
    });
    await pumpSettings(tester, controller);
    expect(find.text('Automatic backups'), findsWidgets);
    expect(find.text('Set a PIN or password first'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('passphrase vaults see the enable switch', (tester) async {
    final controller = await controllerWith();
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.create(
        passphrase: 'orbit-lantern-42',
        factor: 'password',
      );
    });
    await pumpSettings(tester, controller);
    expect(find.text('Set a PIN or password first'), findsNothing);
    final switchTile = find.widgetWithText(SwitchListTile, 'Automatic backups');
    expect(switchTile, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('enabling picks a folder and writes a first backup', (
    tester,
  ) async {
    final sink = FakeSink();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final vault = MemoryVault();
    late Uint8List vaultBytes;
    final backup = AutoBackup(
      sink: sink,
      prefs: prefs,
      readVaultBytes: () async => vaultBytes,
    );
    final controller = VaultController(file: vault, keys: QuietKeys());
    controller.backupOverride = backup;
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.create(
        passphrase: 'orbit-lantern-42',
        factor: 'password',
      );
      vaultBytes = (await vault.read())!;
    });
    await pumpSettings(tester, controller);
    await tester.tap(find.widgetWithText(SwitchListTile, 'Automatic backups'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump(const Duration(milliseconds: 100));
    expect(sink.pickCount, greaterThan(0));
    expect(backup.config.enabled, isTrue);
    expect(sink.files, isNotEmpty, reason: 'a first backup was written');
    expect(find.text('Back up now'), findsOneWidget);
    expect(find.text('Frequency'), findsOneWidget);
    expect(find.text('Backups to keep'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the status line shows the last result', (tester) async {
    final sink = FakeSink();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final vault = MemoryVault();
    late Uint8List vaultBytes;
    final backup = AutoBackup(
      sink: sink,
      prefs: prefs,
      readVaultBytes: () async => vaultBytes,
    );
    final controller = VaultController(file: vault, keys: QuietKeys());
    controller.backupOverride = backup;
    addTearDown(controller.dispose);
    await tester.runAsync(() async {
      await controller.create(
        passphrase: 'orbit-lantern-42',
        factor: 'password',
      );
      vaultBytes = (await vault.read())!;
      await backup.load();
      await backup.configure(
        const AutoBackupConfig(
          enabled: true,
          folder: '/backups',
          folderName: 'backups',
        ),
      );
      await backup.backupNow();
    });
    await pumpSettings(tester, controller);
    expect(find.text('Last backup'), findsOneWidget);
    expect(find.textContaining('sigilbox-'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
