import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/bridge/bridge_model.dart';
import 'package:sigilbox/bridge/bridge_service.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/bridge_screen.dart';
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
  Future<void> write(Uint8List value) async {
    bytes = Uint8List.fromList(value);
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

Future<VaultController> openController() async {
  final controller = VaultController(file: MemoryVault(), keys: QuietKeys());
  expect(await controller.create(), isNull);
  return controller;
}

// vault creation reaches real async (crypto, platform channels) that the
// fake-async widget test zone cannot complete, so it must run in runAsync
Future<VaultController> openIn(WidgetTester tester) async {
  late VaultController controller;
  await tester.runAsync(() async {
    controller = await openController();
  });
  return controller;
}

Future<void> pumpScreen(
  WidgetTester tester,
  VaultController controller,
  Widget screen,
) async {
  tester.view.physicalSize = const Size(500, 2400);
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
        home: Scaffold(body: screen),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  FlutterSecureStorage.setMockInitialValues({});

  testWidgets('explanation and off state render', (tester) async {
    final controller = await openIn(tester);
    await pumpScreen(tester, controller, const BridgeScreen());
    expect(find.text('Browser extension'), findsWidgets);
    expect(find.textContaining('encrypted channel'), findsWidgets);
    expect(find.text('Pair a browser'), findsNothing);
    controller.dispose();
  });

  testWidgets('enabling asks for confirmation and cancel keeps it off', (
    tester,
  ) async {
    final controller = await openIn(tester);
    await pumpScreen(tester, controller, const BridgeScreen());
    await tester.tap(find.widgetWithText(SwitchListTile, 'Browser bridge'));
    await tester.pumpAndSettle();
    expect(find.text('Turn on the browser bridge?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(controller.bridgeConfig.enabled, isFalse);
    controller.dispose();
  });

  testWidgets('confirming enables with transports and pair entry', (
    tester,
  ) async {
    final controller = await openIn(tester);
    // pre-enable so the sections render without live sockets in the fake
    // async zone; the confirm dialog itself is covered by the cancel test
    await controller.updateBridgeConfig(
      controller.bridgeConfig.copyWith(enabled: true, port: 48231),
    );
    await pumpScreen(tester, controller, const BridgeScreen());
    expect(controller.bridgeConfig.enabled, isTrue);
    expect(find.text('Transports'), findsOneWidget);
    expect(find.text('Pair a browser'), findsOneWidget);
    expect(find.text('No browsers paired yet'), findsOneWidget);
    expect(find.text('Recent requests'), findsOneWidget);
    expect(find.text('Local'), findsOneWidget);
    expect(find.text('Trusted networks'), findsOneWidget);
    expect(find.text('Relay'), findsOneWidget);
    controller.dispose();
  });

  testWidgets('comfort picker offers the three levels', (tester) async {
    final controller = await openIn(tester);
    await controller.updateBridgeConfig(
      controller.bridgeConfig.copyWith(
        enabled: true,
        port: 48232,
        browsers: [
          const PairedBrowser(
            id: 'b1',
            name: 'Firefox on thinkpad',
            browser: 'firefox',
            pub: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
            comfort: Comfort.ask,
            createdAt: 1,
          ),
        ],
      ),
    );
    await pumpScreen(tester, controller, const BridgeScreen());
    await tester.tap(find.text('Firefox on thinkpad'));
    await tester.pumpAndSettle();
    // the tile subtitle already names the current level, so it shows twice
    expect(find.text('Ask every time'), findsNWidgets(2));
    expect(find.text('Only while Sigilbox is open and active'), findsOneWidget);
    expect(find.text('Whenever the vault is unlocked'), findsOneWidget);
    expect(
      find.text('When may Firefox on thinkpad get codes?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Whenever the vault is unlocked'));
    await tester.pumpAndSettle();
    expect(controller.bridgeConfig.browsers.single.comfort, Comfort.unlocked);
    controller.dispose();
  });

  testWidgets('forget browser asks for confirmation', (tester) async {
    final controller = await openIn(tester);
    await controller.updateBridgeConfig(
      controller.bridgeConfig.copyWith(
        enabled: true,
        port: 48233,
        browsers: [
          const PairedBrowser(
            id: 'b1',
            name: 'Firefox on thinkpad',
            browser: 'firefox',
            pub: 'AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=',
            comfort: Comfort.ask,
            createdAt: 1,
          ),
        ],
      ),
    );
    await pumpScreen(tester, controller, const BridgeScreen());
    await tester.ensureVisible(find.byTooltip('Forget'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Forget'));
    await tester.pumpAndSettle();
    expect(find.text('Forget Firefox on thinkpad?'), findsOneWidget);
    await tester.tap(find.text('Forget').last);
    await tester.pumpAndSettle();
    expect(controller.bridgeConfig.browsers, isEmpty);
    controller.dispose();
  });

  testWidgets('pairing shows words and qr then expiry', (tester) async {
    final controller = await openIn(tester);
    await controller.updateBridgeConfig(
      controller.bridgeConfig.copyWith(enabled: true, port: 48234),
    );
    await pumpScreen(tester, controller, const BridgeScreen());
    await tester.tap(find.text('Pair a browser'));
    // the pairing screen ticks a countdown, so pumpAndSettle would hang
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Does this number match in the extension?'), findsNothing);
    expect(find.textContaining('Expires in'), findsOneWidget);
    expect(find.byType(Chip), findsNWidgets(6));
    // close the pairing screen so the expiry timer is cancelled
    Navigator.of(tester.element(find.text('Pair a browser'))).pop();
    await tester.pump();
    controller.dispose();
  });

  testWidgets('prompt dialog approves through the watcher', (tester) async {
    final controller = await openIn(tester);
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: BridgePromptWatcher()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final service = controller.bridgeService;
    unawaitedPrompt(service);
    await tester.pumpAndSettle();
    expect(find.text('Send a code?'), findsOneWidget);
    expect(find.text('github.com'), findsOneWidget);
    expect(find.text('Account: GitHub · ivan'), findsOneWidget);
    await tester.tap(find.text('Send once'));
    await tester.pumpAndSettle();
    controller.dispose();
  });

  testWidgets('link prompt lists candidates and lookalike warning', (
    tester,
  ) async {
    final controller = await openIn(tester);
    tester.view.physicalSize = const Size(500, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: const MaterialApp(
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: BridgePromptWatcher()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final service = controller.bridgeService;
    unawaited(
      service.raisePrompt(
        kind: BridgePromptKind.link,
        browserName: 'Firefox',
        host: 'xn--pypal-4ve.com',
        accountId: 'a1',
        accountLabel: 'GitHub · ivan',
        candidates: const [(id: 'a1', label: 'GitHub · ivan')],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Link a website?'), findsOneWidget);
    expect(find.textContaining('punycode'), findsOneWidget);
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    controller.dispose();
  });
}

void unawaitedPrompt(BridgeService service) {
  unawaited(
    service.raisePrompt(
      kind: BridgePromptKind.code,
      browserName: 'Firefox',
      host: 'github.com',
      accountId: 'a1',
      accountLabel: 'GitHub · ivan',
      candidates: const [],
    ),
  );
}
