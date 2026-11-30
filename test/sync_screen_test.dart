import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/sync/sync_merge.dart';
import 'package:sigilbox/sync/sync_model.dart';
import 'package:sigilbox/sync/sync_channel.dart';
import 'package:sigilbox/sync/sync_service.dart';
import 'package:sigilbox/sync/sync_transport.dart';
import 'package:sigilbox/ui/sync_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

class _MemoryVault implements VaultFile {
  Uint8List? data;
  @override
  Future<bool> exists() async => data != null;
  @override
  Future<Uint8List?> read() async => data;
  @override
  Future<void> write(Uint8List bytes) async {
    data = Uint8List.fromList(bytes);
  }

  @override
  Future<void> delete() async {
    data = null;
  }
}

class _QuietKeys extends SecureKeys {
  @override
  bool get canHoldKey => false;
}

class _Host implements SyncHost {
  _Host(this.config);
  SyncConfig config;
  @override
  bool isUnlocked = true;
  @override
  SyncConfig get syncConfig => config;
  @override
  SyncSnapshot snapshotForSync() =>
      const SyncSnapshot(accounts: [], tombstones: {});
  @override
  Future<MergeReport> applySyncMerge(
    SyncSnapshot remote, {
    bool force = false,
  }) async => MergeReport();
  @override
  Future<void> updateSyncConfig(SyncConfig next) async {
    config = next;
  }
}

class _Transport implements SyncTransport {
  @override
  void bindBroadcast(String address, int prefix) {}
  @override
  Stream<Beacon> get beacons => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  Future<SyncPipe> connect(String host, int port) =>
      throw StateError('unreachable');
  @override
  Future<SyncListener> listen(String address) => throw StateError('no listen');
  @override
  Future<void> sendBeacon(int tcpPort, Uint8List tag) async {}
}

class _Probe implements NetworkProbe {
  @override
  Future<NetworkState> current() async => const NetworkState(
    transport: NetworkTransportKind.wifi,
    gateway: '192.168.1.1',
    prefix: 24,
    address: '192.168.1.50',
  );
  @override
  Stream<NetworkState> get changes => const Stream.empty();

  @override
  void dispose() {}
}

SyncService fakeService(SyncConfig config) {
  return SyncService(
    host: _Host(config),
    transport: _Transport(),
    probe: _Probe(),
  );
}

Future<VaultController> openController() async {
  final controller = VaultController(file: _MemoryVault(), keys: _QuietKeys());
  await controller.create(passphrase: '246810', factor: 'pin');
  return controller;
}

Future<void> pumpScreen(
  WidgetTester tester,
  VaultController controller,
  SyncService service,
) async {
  await tester.pumpWidget(
    ChangeNotifierProvider<VaultController>.value(
      value: controller,
      child: MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: SyncScreen(service: service),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  late VaultController controller;

  setUpAll(() async {
    controller = await openController();
  });

  Future<void> resetConfig(SyncConfig config) async {
    await controller.updateSyncConfig(config);
  }

  testWidgets('off state explains what sync shares', (tester) async {
    await resetConfig(SyncConfig.empty);
    await pumpScreen(tester, controller, fakeService(SyncConfig.empty));
    expect(find.textContaining('including Steam login tokens'), findsWidgets);
    expect(find.text('Turn on sync'), findsOneWidget);
  });

  testWidgets('enabling asks for a device name first', (tester) async {
    await pumpScreen(tester, controller, fakeService(SyncConfig.empty));
    await tester.tap(find.text('Turn on sync'));
    await tester.pumpAndSettle();
    expect(find.text('Device name'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'pixel');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on sync?'), findsOneWidget);
    expect(find.textContaining('No servers'), findsOneWidget);
  });

  testWidgets('paired device list renders names and actions', (tester) async {
    final peer = SyncPeer(
      id: 'bb',
      name: 'laptop',
      pub: base64Encode(List.filled(32, 1)),
      addedAt: 1,
    );
    await tester.runAsync(
      () => controller.updateSyncConfig(
        SyncConfig(enabled: true, deviceName: 'pixel', peers: [peer]),
      ),
    );
    final config = controller.syncConfig;
    await pumpScreen(tester, controller, fakeService(config));
    expect(find.text('laptop'), findsOneWidget);
    expect(find.text('Sync now'), findsWidgets);
    expect(find.text('Forget'), findsOneWidget);
    expect(find.text('Pair a device'), findsOneWidget);
    expect(find.text('Trust this network'), findsOneWidget);
  });

  testWidgets('paired device without name falls back to id', (tester) async {
    final peer = SyncPeer(
      id: 'aa11',
      name: '',
      pub: base64Encode(List.filled(32, 1)),
      addedAt: 1,
    );
    await tester.runAsync(
      () => controller.updateSyncConfig(
        SyncConfig(enabled: true, deviceName: 'pixel', peers: [peer]),
      ),
    );
    await pumpScreen(tester, controller, fakeService(controller.syncConfig));
    expect(find.text('aa11'), findsOneWidget);
  });

  testWidgets('forget asks for confirmation', (tester) async {
    final peer = SyncPeer(
      id: 'bb',
      name: 'laptop',
      pub: base64Encode(List.filled(32, 1)),
      addedAt: 1,
    );
    await tester.runAsync(
      () => controller.updateSyncConfig(
        SyncConfig(enabled: true, deviceName: 'pixel', peers: [peer]),
      ),
    );
    await pumpScreen(tester, controller, fakeService(controller.syncConfig));
    await tester.tap(find.text('Forget'));
    await tester.pumpAndSettle();
    expect(find.text('Forget device?'), findsOneWidget);
  });
}
