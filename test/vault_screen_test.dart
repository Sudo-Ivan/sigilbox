import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/models/appearance.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/account_mark.dart';
import 'package:sigilbox/ui/add_flow.dart';
import 'package:sigilbox/ui/vault_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';

Account draftAccount(
  String issuer,
  String name, {
  String group = '',
  bool favorite = false,
}) => normalizeDraft(
  issuer: issuer,
  name: name,
  secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
  kind: OtpKind.totp,
  algorithm: OtpAlgorithm.sha1,
  digits: 6,
  period: 30,
  counter: 0,
  group: group,
  sort: 0,
  note: '',
  favorite: favorite,
);

class MemoryVault implements VaultFile {
  Uint8List? bytes;
  bool failWrites = false;

  @override
  Future<void> delete() async {
    bytes = null;
  }

  @override
  Future<bool> exists() async => bytes != null;

  @override
  Future<Uint8List?> read() async {
    final value = bytes;
    return value == null ? null : Uint8List.fromList(value);
  }

  @override
  Future<void> write(Uint8List value) async {
    if (failWrites) throw StateError('disk full');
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

Future<VaultController> seededController({
  MemoryVault? file,
  List<Account> accounts = const [],
}) async {
  final vault = file ?? MemoryVault();
  final controller = VaultController(file: vault, keys: QuietKeys());
  expect(await controller.create(), isNull);
  for (final account in accounts) {
    expect(await controller.saveAccount(account), isNull);
  }
  return controller;
}

Future<void> pumpVault(
  WidgetTester tester,
  VaultController controller, {
  Size size = const Size(390, 844),
  double textScale = 1.0,
  bool reduceMotion = false,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: controller,
      child: MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: theme ?? AppTheme.dark,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: child!,
        ),
        home: const VaultScreen(),
      ),
    ),
  );
  await settle(tester);
}

Future<void> settle(WidgetTester tester, [int times = 12]) async {
  for (var i = 0; i < times; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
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

  List<Account> seeds() => [
    draftAccount('GitHub', 'alex@example.com', favorite: true),
    draftAccount('Discord', 'alexw', group: 'social'),
    draftAccount('Proton', 'alexw@example.com', group: 'mail'),
  ];

  testWidgets('mobile list renders the accounts', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(390, 844));
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Discord'), findsOneWidget);
    expect(find.text('Sigilbox'), findsOneWidget);
    expect(find.text('Add account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop grid renders with the sidebar', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(1280, 800));
    expect(find.text('All accounts'), findsOneWidget);
    expect(find.text('Favorites'), findsOneWidget);
    expect(find.text('Sync'), findsOneWidget);
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.byType(GridView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a code shows the inline copied state', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller);
    await tester.tap(find.text('GitHub'));
    await tester.pump();
    expect(find.text('Copied'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('Copied'), findsNothing);
  });

  testWidgets('long press opens the tile popup menu', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller);
    await tester.longPress(find.text('GitHub'));
    await settle(tester);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Unpin'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('secondary tap opens the tile popup menu on desktop', (
    tester,
  ) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(1280, 800));
    await tester.tapAt(
      tester.getCenter(find.text('GitHub')),
      buttons: kSecondaryMouseButton,
    );
    await settle(tester);
    expect(find.text('Copy'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the add button opens the add page on mobile', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller);
    await tester.tap(find.text('Add account'));
    await settle(tester);
    expect(find.byType(AddAccountPage), findsOneWidget);
    expect(find.text('Paste a link'), findsOneWidget);
    expect(find.text('Enter manually'), findsOneWidget);
    expect(find.text('Import a file'), findsOneWidget);
    expect(find.text('Set up Steam Guard'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('the add button opens an anchored menu on desktop', (
    tester,
  ) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(1280, 800));
    await tester.tap(find.text('Add account'));
    await settle(tester);
    expect(find.byType(AddAccountPage), findsNothing);
    expect(find.byType(PopupMenuItem<String>), findsWidgets);
    expect(find.text('Paste a link'), findsOneWidget);
    expect(find.text('Set up Steam Guard'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
  });

  testWidgets('icon picker opens as a page on mobile and returns a choice', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await pickServiceIcon(context, null);
              },
              child: const Text('open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open picker'));
    await settle(tester);
    expect(find.text('Choose an icon'), findsOneWidget);
    expect(find.text('Letter'), findsOneWidget);
    await tester.tap(find.text('Letter'));
    await settle(tester);
    expect(result, 'generic');
  });

  testWidgets('icon picker opens as a dialog on desktop', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.dark,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await pickServiceIcon(context, null);
              },
              child: const Text('open picker'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open picker'));
    await settle(tester);
    expect(find.text('Choose an icon'), findsNothing);
    expect(find.byType(Dialog), findsOneWidget);
    expect(find.text('Letter'), findsOneWidget);
    await tester.tap(find.text('Auto'));
    await settle(tester);
    expect(result, 'auto');
  });

  testWidgets('search filters the list', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller);
    await tester.enterText(find.byType(TextField).first, 'git');
    await settle(tester);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Discord'), findsNothing);
    expect(find.text('Proton'), findsNothing);
  });

  testWidgets('the favorites filter shows only favorites', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(1280, 800));
    await tester.tap(find.text('Favorites'));
    await settle(tester);
    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('Discord'), findsNothing);
  });

  testWidgets('group chips filter on mobile', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller);
    await tester.tap(find.text('social'));
    await settle(tester);
    expect(find.text('Discord'), findsOneWidget);
    expect(find.text('GitHub'), findsNothing);
  });

  testWidgets('empty state shows the sigil art prompt', (tester) async {
    final controller = await seededController();
    await pumpVault(tester, controller);
    expect(find.text('No accounts yet'), findsOneWidget);
    expect(
      find.text('Add a TOTP, HOTP, or Steam Guard account.'),
      findsOneWidget,
    );
  });

  testWidgets('the save failed banner is visible after a failed write', (
    tester,
  ) async {
    final file = MemoryVault();
    final controller = await seededController(file: file);
    file.failWrites = true;
    await controller.saveAccount(draftAccount('GitHub', 'alex'));
    expect(controller.saveFailed, isTrue);
    await pumpVault(tester, controller);
    expect(find.textContaining('Could not save your changes'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at text scale 1.5 on small phone', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(
      tester,
      controller,
      size: const Size(360, 640),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no overflow at text scale 1.5 on desktop', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(
      tester,
      controller,
      size: const Size(1280, 800),
      textScale: 1.5,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('ctrl n opens the desktop add menu and escape closes it', (
    tester,
  ) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, size: const Size(1280, 800));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyN);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await settle(tester);
    expect(find.text('Paste a link'), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Paste a link'), findsNothing);
  });

  testWidgets('reduce motion renders without animation errors', (tester) async {
    final controller = await seededController(accounts: seeds());
    await pumpVault(tester, controller, reduceMotion: true);
    expect(find.text('GitHub'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vault renders without overflow in every theme at scale 1.5', (
    tester,
  ) async {
    for (final mode in AppThemeMode.values) {
      final controller = await seededController(
        accounts: [
          draftAccount('GitHub', 'alex'),
          draftAccount('Steam', 'morgan'),
        ],
      );
      await pumpVault(
        tester,
        controller,
        size: const Size(360, 640),
        textScale: 1.5,
        theme: AppTheme.build(AppearanceSettings(themeMode: mode)),
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'small phone ${mode.name}',
      );
    }
    for (final mode in AppThemeMode.values) {
      final controller = await seededController(
        accounts: [draftAccount('GitHub', 'alex')],
      );
      await pumpVault(
        tester,
        controller,
        size: const Size(1280, 800),
        textScale: 1.5,
        theme: AppTheme.build(AppearanceSettings(themeMode: mode)),
      );
      expect(tester.takeException(), isNull, reason: 'desktop ${mode.name}');
    }
  });
}
