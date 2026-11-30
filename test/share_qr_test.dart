import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/share_qr_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:sigilbox/l10n/l10n.dart';

Account account({
  String id = 'a1',
  String issuer = 'Example',
  String name = 'alice@example.com',
  String secret = 'JBSWY3DPEHPK3PXP',
  SecretEncoding encoding = SecretEncoding.base32,
  OtpKind kind = OtpKind.totp,
  OtpAlgorithm algorithm = OtpAlgorithm.sha1,
  int digits = 6,
  int period = 30,
  int counter = 0,
}) {
  return Account(
    id: id,
    issuer: issuer,
    name: name,
    secret: secret,
    encoding: encoding,
    kind: kind,
    algorithm: algorithm,
    digits: digits,
    period: period,
    counter: counter,
    group: '',
    sort: 0,
    note: '',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  group('share uri round trips through parseImport', () {
    Future<void> roundTrip(Account input) async {
      final uri = otpauthUri(input);
      final batch = await parseImport(Uint8List.fromList(utf8.encode(uri)));
      expect(batch.accounts, hasLength(1), reason: uri);
      final parsed = batch.accounts.single;
      expect(parsed.secretBytes, input.secretBytes);
      expect(parsed.kind, input.kind);
      expect(parsed.digits, input.kind == OtpKind.steam ? 5 : input.digits);
      expect(parsed.period, input.period);
      expect(parsed.algorithm, input.algorithm);
      if (input.kind == OtpKind.hotp) expect(parsed.counter, input.counter);
      expect(parsed.issuer, input.issuer);
      expect(parsed.name, input.name);
    }

    test('totp sha1 6 digits', () async => roundTrip(account()));
    test('hotp keeps the counter', () async {
      await roundTrip(account(kind: OtpKind.hotp, counter: 41));
    });
    test('sha256 and sha512', () async {
      await roundTrip(account(algorithm: OtpAlgorithm.sha256));
      await roundTrip(account(algorithm: OtpAlgorithm.sha512));
    });
    test('7 and 8 digits', () async {
      await roundTrip(account(digits: 7));
      await roundTrip(account(digits: 8));
    });
    test('steam accounts keep the steam encoder', () async {
      final steam = account(
        kind: OtpKind.steam,
        encoding: SecretEncoding.base64,
        secret: base64Encode(List.generate(20, (i) => i * 7 % 256)),
        digits: 5,
      );
      final uri = otpauthUri(steam);
      expect(uri, contains('encoder=steam'));
      await roundTrip(steam);
    });
    test('special characters in issuer and name survive', () async {
      await roundTrip(
        account(issuer: 'Müller & Söhne', name: 'user+tag@example.com'),
      );
    });
  });

  group('share qr screen', () {
    testWidgets('renders the label but never the secret', (tester) async {
      final secureCalls = <bool>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          const MethodChannel('dev.quad4.sigilbox/guard'),
          null,
        ),
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('dev.quad4.sigilbox/guard'),
        (call) async {
          if (call.method == 'setSecure') {
            secureCalls.add(call.arguments['on'] as bool);
          }
          return null;
        },
      );
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await tester.runAsync(() async {
        await controller.create(passphrase: 'orbit42', factor: 'password');
        await controller.saveAccount(account());
      });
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
            home: ShareQrScreen(accountId: 'a1'),
          ),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Example (alice@example.com)'), findsOneWidget);
      expect(find.textContaining('JBSWY3DPEHPK3PXP'), findsNothing);
      expect(
        find.textContaining('Anyone who scans this can generate your codes'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
      // secure flag forced on while the qr is visible
      expect(secureCalls, contains(true));
    });

    testWidgets('secure flag is restored when the page closes', (tester) async {
      final secureCalls = <bool>[];
      final messenger = tester.binding.defaultBinaryMessenger;
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          const MethodChannel('dev.quad4.sigilbox/guard'),
          null,
        ),
      );
      messenger.setMockMethodCallHandler(
        const MethodChannel('dev.quad4.sigilbox/guard'),
        (call) async {
          if (call.method == 'setSecure') {
            secureCalls.add(call.arguments['on'] as bool);
          }
          return null;
        },
      );
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await tester.runAsync(() async {
        await controller.create(passphrase: 'orbit42', factor: 'password');
        await controller.saveAccount(account());
      });
      var fakeNow = DateTime.now();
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
            home: Builder(
              builder: (context) => FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ShareQrScreen(accountId: 'a1', clock: () => fakeNow),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // controller default has blockScreenshots on, but force it off so the
      // restore value differs from the forced-on value
      controller.settings = controller.settings.copyWith(
        blockScreenshots: false,
      );
      fakeNow = fakeNow.add(const Duration(seconds: 61));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pump();
      expect(find.byType(ShareQrScreen), findsNothing);
      expect(secureCalls.first, isTrue);
      expect(secureCalls.last, isFalse);
    });

    testWidgets('the countdown closes the page', (tester) async {
      final controller = VaultController(
        file: MemoryVault(),
        keys: QuietKeys(),
      );
      addTearDown(controller.dispose);
      await tester.runAsync(() async {
        await controller.create(passphrase: 'orbit42', factor: 'password');
        await controller.saveAccount(account());
      });
      var pushed = false;
      var fakeNow = DateTime.now();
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
            home: Builder(
              builder: (context) => FilledButton(
                onPressed: () {
                  pushed = true;
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          ShareQrScreen(accountId: 'a1', clock: () => fakeNow),
                    ),
                  );
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(pushed, isTrue);
      expect(find.byType(ShareQrScreen), findsOneWidget);
      // advance past the 60 second lifetime
      fakeNow = fakeNow.add(const Duration(seconds: 61));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ShareQrScreen), findsNothing);
    });
  });
}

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
