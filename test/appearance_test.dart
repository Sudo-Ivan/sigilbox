import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/models/appearance.dart';
import 'package:sigilbox/state/appearance_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/appearance_screen.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/l10n/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppearanceSettings parsing', () {
    test('garbage prefs fall back to defaults', () {
      final settings = AppearanceSettings.fromPrefs({
        'themeMode': 'neon',
        'accent': 42,
        'customAccent': 'red',
        'uiFont': 'comic',
        'textScale': 'big',
        'density': -1,
        'codeSize': double.nan,
        'cornerStyle': 'roundish',
        'showRings': 'yes',
        'reduceMotion': 7,
      });
      expect(settings.themeMode, AppThemeMode.sigilDark);
      expect(settings.accent, AccentPreset.copper);
      expect(settings.customAccent, isNull);
      expect(settings.uiFont, UiFont.inter);
      expect(settings.textScale, 1.0);
      expect(settings.density, AppDensity.comfortable);
      expect(settings.codeSize, CodeSize.medium);
      expect(settings.cornerStyle, CornerStyle.rounded);
      expect(settings.showRings, isTrue);
      expect(settings.reduceMotion, MotionOverride.system);
    });

    test('round trips through prefs', () {
      const original = AppearanceSettings(
        themeMode: AppThemeMode.dusk,
        accent: AccentPreset.teal,
        uiFont: UiFont.plex,
        codeFont: CodeFont.jetbrainsMono,
        textScale: 1.15,
        density: AppDensity.compact,
        codeSize: CodeSize.large,
        cornerStyle: CornerStyle.sharp,
        showRings: false,
        reduceMotion: MotionOverride.on,
      );
      final parsed = AppearanceSettings.fromPrefs(original.toPrefs());
      expect(parsed.themeMode, original.themeMode);
      expect(parsed.accent, original.accent);
      expect(parsed.textScale, original.textScale);
      expect(parsed.density, original.density);
      expect(parsed.codeSize, original.codeSize);
      expect(parsed.cornerStyle, original.cornerStyle);
      expect(parsed.showRings, isFalse);
      expect(parsed.reduceMotion, MotionOverride.on);
    });

    test('out of range text scale is clamped on parse', () {
      expect(
        AppearanceSettings.fromPrefs({'textScale': 5.0}).textScale,
        AppearanceSettings.maxTextScale,
      );
      expect(
        AppearanceSettings.fromPrefs({'textScale': 0.1}).textScale,
        AppearanceSettings.minTextScale,
      );
    });

    test('total scale never exceeds the cap against the OS scale', () {
      const settings = AppearanceSettings(textScale: 1.5);
      expect(settings.clampedTextScale(1.0), 1.5);
      expect(settings.clampedTextScale(2.0) * 2.0, lessThanOrEqualTo(2.0));
      expect(settings.clampedTextScale(0.0), 1.5);
    });

    test('out of range custom accent is rejected', () {
      expect(
        AppearanceSettings.fromPrefs({'customAccent': -5}).customAccent,
        isNull,
      );
      expect(
        AppearanceSettings.fromPrefs({'customAccent': 0x100000000})
            .customAccent,
        isNull,
      );
      expect(
        AppearanceSettings.fromPrefs({'customAccent': 0xFFD7A15E}).customAccent,
        0xFFD7A15E,
      );
    });
  });

  group('luminance math', () {
    test('matches WCAG reference values', () {
      expect(relativeLuminance(const Color(0xFFFFFFFF)), closeTo(1.0, 0.001));
      expect(relativeLuminance(const Color(0xFF000000)), closeTo(0.0, 0.001));
      expect(
        contrastRatio(const Color(0xFFFFFFFF), const Color(0xFF000000)),
        closeTo(21.0, 0.05),
      );
      // WCAG worked example: #777777 on white is 4.48:1
      expect(
        contrastRatio(const Color(0xFF777777), const Color(0xFFFFFFFF)),
        closeTo(4.48, 0.05),
      );
    });
  });

  group('palette contrast matrix', () {
    for (final mode in AppThemeMode.values) {
      for (final accent in AccentPreset.values) {
        test('${mode.name} with ${accent.name} meets AA', () {
          for (final platform in Brightness.values) {
            final palette = sigilPalette(
              AppearanceSettings(themeMode: mode, accent: accent),
              platform: platform,
            );
            expect(
              contrastRatio(palette.paper, palette.ink),
              greaterThanOrEqualTo(4.5),
              reason: 'paper on ink ${mode.name}',
            );
            expect(
              contrastRatio(palette.mist, palette.ink),
              greaterThanOrEqualTo(4.5),
              reason: 'mist on ink ${mode.name}',
            );
            expect(
              contrastRatio(palette.accentInk, palette.accent),
              greaterThanOrEqualTo(4.5),
              reason: 'ink on accent ${mode.name} ${accent.name}',
            );
            expect(
              contrastRatio(palette.accent, palette.ink),
              greaterThanOrEqualTo(3.0),
              reason: 'accent on ink ${mode.name} ${accent.name}',
            );
          }
        });
      }
    }

    test('a too-dark custom accent is lightened for dark surfaces', () {
      final palette = sigilPalette(
        const AppearanceSettings(customAccent: 0xFF1A2B4C),
      );
      expect(palette.accentAdjusted, isTrue);
      expect(
        contrastRatio(palette.accent, palette.ink),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('a too-light custom accent is darkened for light surfaces', () {
      final palette = sigilPalette(
        const AppearanceSettings(
          themeMode: AppThemeMode.paperLight,
          customAccent: 0xFFF4F1E8,
        ),
      );
      expect(palette.accentAdjusted, isTrue);
      expect(
        contrastRatio(palette.accent, palette.ink),
        greaterThanOrEqualTo(3.0),
      );
    });

    test('a readable custom accent passes through untouched', () {
      final palette = sigilPalette(
        const AppearanceSettings(customAccent: 0xFF5BC5B8),
      );
      expect(palette.accentAdjusted, isFalse);
      expect(palette.accent, const Color(0xFF5BC5B8));
    });

    test('accent ink picks the more legible of black and white', () {
      expect(accentInkFor(const Color(0xFF111111)), const Color(0xFFFAFAFA));
      expect(accentInkFor(const Color(0xFFEEEEEE)), const Color(0xFF121214));
    });
  });

  group('ThemeData builds', () {
    test('every combination builds a valid theme', () {
      for (final mode in AppThemeMode.values) {
        for (final accent in AccentPreset.values) {
          final theme = AppTheme.build(
            AppearanceSettings(themeMode: mode, accent: accent),
          );
          expect(theme.extension<SigilPalette>(), isNotNull);
          expect(theme.extension<SigilStyle>(), isNotNull);
          expect(
            theme.brightness,
            mode == AppThemeMode.paperLight
                ? Brightness.light
                : Brightness.dark,
          );
        }
      }
    });

    test('contrast theme uses thicker borders', () {
      final theme = AppTheme.build(
        const AppearanceSettings(themeMode: AppThemeMode.contrast),
      );
      expect(theme.extension<SigilStyle>()!.borderWidth, 1.5);
    });
  });

  group('appearance screen', () {
    Future<AppearanceController> pumpScreen(
      WidgetTester tester, {
      Size size = const Size(1280, 800),
    }) async {
      SharedPreferences.setMockInitialValues({});
      final controller = AppearanceController();
      await controller.load();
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
            home: const AppearanceScreen(),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      return controller;
    }

    testWidgets('theme swatch changes persist and restore', (tester) async {
      final controller = await pumpScreen(tester);
      await tester.tap(find.text('Dusk').first);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(controller.settings.themeMode, AppThemeMode.dusk);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sigilbox.appearance.themeMode'), 'dusk');

      final fresh = AppearanceController();
      await fresh.load();
      expect(fresh.settings.themeMode, AppThemeMode.dusk);
    });

    testWidgets('accent dot change persists', (tester) async {
      final controller = await pumpScreen(tester);
      await tester.scrollUntilVisible(
        find.bySemanticsLabel('Teal accent'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.tap(find.bySemanticsLabel('Teal accent'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(controller.settings.accent, AccentPreset.teal);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('sigilbox.appearance.accent'), 'teal');
    });

    testWidgets('density segmented control updates settings', (tester) async {
      final controller = await pumpScreen(tester);
      await tester.scrollUntilVisible(
        find.text('Compact'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.tap(find.text('Compact'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(controller.settings.density, AppDensity.compact);
    });

    testWidgets('rings switch persists', (tester) async {
      final controller = await pumpScreen(tester);
      await tester.scrollUntilVisible(
        find.text('Countdown rings'),
        240,
        scrollable: find.byType(Scrollable).first,
      );
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      await tester.tap(find.text('Countdown rings'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(controller.settings.showRings, isFalse);
    });

    testWidgets('renders without overflow on phone size', (tester) async {
      await pumpScreen(tester, size: const Size(390, 844));
      expect(tester.takeException(), isNull);
      expect(find.text('Preview'), findsOneWidget);
    });

    testWidgets('renders without overflow at text scale 1.5', (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final controller = AppearanceController();
      await controller.load();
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
                  .copyWith(textScaler: const TextScaler.linear(1.5)),
              child: child!,
            ),
            home: const AppearanceScreen(),
          ),
        ),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('guard rails', () {
    test('no static AppColors color usage remains in lib/ui', () {
      final offenders = <String>[];
      for (final entity in Directory('lib/ui').listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final source = entity.readAsStringSync();
        if (source.contains('AppColors.')) offenders.add(entity.path);
      }
      expect(offenders, isEmpty, reason: offenders.join(', '));
    });

    test('disguise screen ignores the user palette', () {
      final source = File('lib/ui/disguise.dart').readAsStringSync();
      expect(source.contains('context.palette'), isFalse);
      expect(source.contains('SigilPalette'), isFalse);
    });
  });
}
