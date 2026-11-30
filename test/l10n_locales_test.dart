import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/l10n/gen/app_localizations_de.dart';
import 'package:sigilbox/l10n/gen/app_localizations_es.dart';
import 'package:sigilbox/l10n/gen/app_localizations_fr.dart';
import 'package:sigilbox/l10n/gen/app_localizations_it.dart';
import 'package:sigilbox/l10n/gen/app_localizations_pt.dart';
import 'package:sigilbox/l10n/gen/app_localizations_ar.dart';
import 'package:sigilbox/l10n/gen/app_localizations_ja.dart';
import 'package:sigilbox/l10n/gen/app_localizations_ko.dart';
import 'package:sigilbox/l10n/gen/app_localizations_ru.dart';
import 'package:sigilbox/l10n/gen/app_localizations_tr.dart';
import 'package:sigilbox/l10n/gen/app_localizations_zh.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/services/secure_keys.dart';
import 'package:sigilbox/services/vault_backend.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/lock_screen.dart';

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

  group('translated locales structure', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;

    for (final loc in [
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
    ]) {
      test('$loc keys non-empty with matching placeholders', () {
        final data = jsonDecode(
          File('lib/l10n/app_$loc.arb').readAsStringSync(),
        ) as Map<String, dynamic>;
        final placeholderRe = RegExp(r'\{(\w+)[,}]');
        for (final key in en.keys) {
          if (key.startsWith('@')) continue;
          final value = data[key];
          expect(value, isA<String>(), reason: '$loc.$key missing');
          expect((value as String).isNotEmpty, isTrue, reason: '$loc.$key');
          final enPh = placeholderRe
              .allMatches(en[key] as String)
              .map((m) => m.group(1))
              .toSet();
          final ph = placeholderRe
              .allMatches(value)
              .map((m) => m.group(1))
              .toSet();
          expect(ph, enPh, reason: '$loc.$key placeholders');
        }
      });
    }

    test('plural resolution does not throw for sample counts', () {
      final cases = [0, 1, 2, 5, 21];
      final es = AppLocalizationsEs();
      final fr = AppLocalizationsFr();
      final pt = AppLocalizationsPt();
      final it = AppLocalizationsIt();
      final tr = AppLocalizationsTr();
      final zh = AppLocalizationsZh();
      final ja = AppLocalizationsJa();
      final ko = AppLocalizationsKo();
      final ru = AppLocalizationsRu();
      final ar = AppLocalizationsAr();
      final de = AppLocalizationsDe();
      final en = AppLocalizationsEn();
      for (final count in cases) {
        for (final l10n in [en, es, fr, de, pt, it, tr, zh, ja, ko, ru, ar]) {
          expect(l10n.accountsCount(count), isNotEmpty);
          expect(l10n.importSummary(count), isNotEmpty);
          expect(l10n.importSkipped(count), isNotEmpty);
          expect(l10n.durationMinutes(count), isNotEmpty);
          expect(l10n.steamConfirmationsWaiting(count), isNotEmpty);
          expect(l10n.shareQrClosesIn(count), isNotEmpty);
        }
      }
      // spot check translations landed
      expect(es.cancel, 'Cancelar');
      expect(fr.cancel, 'Annuler');
      expect(de.cancel, 'Abbrechen');
      expect(en.cancel, 'Cancel');
      // arabic plural categories across the full CLDR range
      for (final count in [3, 11, 100]) {
        expect(ar.accountsCount(count), isNotEmpty);
        expect(ar.durationMinutes(count), isNotEmpty);
        expect(ar.importSummary(count), isNotEmpty);
      }
    });
  });

  group('lock screen in translated locales', () {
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

    for (final loc in [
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
    ]) {
      testWidgets('lock screen renders in $loc at 360x640', (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        final controller = await lockedController(tester);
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
                child: child ?? const SizedBox.shrink(),
              ),
              home: const LockScreen(),
            ),
          ),
        );
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull);
        if (loc == 'ar') {
          final ctx = tester.element(find.byType(LockScreen));
          expect(Directionality.of(ctx), TextDirection.rtl);
        }
      });
    }
  });
}
