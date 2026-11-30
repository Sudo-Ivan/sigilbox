import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:sigilbox/models/appearance.dart';
import 'package:sigilbox/ui/palette.dart';

class AppColors {
  static const ink = Color(0xFF0A0A0B);
  static const raised = Color(0xFF16161A);
  static const hover = Color(0xFF1E1E24);
  static const mist = Color(0xFFA1A1AA);
  static const paper = Color(0xFFFAFAFA);
  static const paperSoft = Color(0xFFF4F4F5);
  static const line = Color(0xFF26262C);
  static const copper = Color(0xFFD7A15E);
  static const copperDeep = Color(0xFF1A1208);
  static const danger = Color(0xFFE5484D);
}

/// Non-color style values derived from the appearance settings.
class SigilStyle extends ThemeExtension<SigilStyle> {
  const SigilStyle({
    required this.cardRadius,
    required this.controlRadius,
    required this.dialogRadius,
    required this.cardPadding,
    required this.listGap,
    required this.minTileHeight,
    required this.codeFontFamily,
    required this.codeSize,
    required this.showRings,
    required this.motion,
    required this.borderWidth,
  });

  final double cardRadius;
  final double controlRadius;
  final double dialogRadius;
  final double cardPadding;
  final double listGap;
  final double minTileHeight;
  final String? codeFontFamily;
  final double codeSize;
  final bool showRings;
  final MotionOverride motion;
  final double borderWidth;

  @override
  SigilStyle copyWith({
    double? cardRadius,
    double? controlRadius,
    double? dialogRadius,
    double? cardPadding,
    double? listGap,
    double? minTileHeight,
    String? codeFontFamily,
    double? codeSize,
    bool? showRings,
    MotionOverride? motion,
    double? borderWidth,
  }) {
    return SigilStyle(
      cardRadius: cardRadius ?? this.cardRadius,
      controlRadius: controlRadius ?? this.controlRadius,
      dialogRadius: dialogRadius ?? this.dialogRadius,
      cardPadding: cardPadding ?? this.cardPadding,
      listGap: listGap ?? this.listGap,
      minTileHeight: minTileHeight ?? this.minTileHeight,
      codeFontFamily: codeFontFamily ?? this.codeFontFamily,
      codeSize: codeSize ?? this.codeSize,
      showRings: showRings ?? this.showRings,
      motion: motion ?? this.motion,
      borderWidth: borderWidth ?? this.borderWidth,
    );
  }

  @override
  SigilStyle lerp(SigilStyle other, double t) => t < 0.5 ? this : other;
}

extension StyleAccess on BuildContext {
  SigilStyle get sigilStyle {
    return Theme.of(this).extension<SigilStyle>() ??
        sigilStyleFor(const AppearanceSettings());
  }
}

String? uiFontFamily(UiFont font) {
  return switch (font) {
    UiFont.inter => 'Inter',
    UiFont.atkinson => 'Atkinson Hyperlegible',
    UiFont.plex => 'IBM Plex Sans',
    UiFont.system => null,
  };
}

String? codeFontFamily(CodeFont font) {
  return switch (font) {
    CodeFont.inherit => null,
    CodeFont.jetbrainsMono => 'JetBrains Mono',
    CodeFont.plexMono => 'IBM Plex Mono',
  };
}

SigilStyle sigilStyleFor(AppearanceSettings appearance) {
  final corner = switch (appearance.cornerStyle) {
    CornerStyle.sharp => 6.0,
    CornerStyle.rounded => 14.0,
    CornerStyle.round => 22.0,
  };
  final (padding, gap, tile) = switch (appearance.density) {
    AppDensity.compact => (10.0, 8.0, 44.0),
    AppDensity.comfortable => (14.0, 12.0, 52.0),
    AppDensity.spacious => (20.0, 16.0, 60.0),
  };
  final code = switch (appearance.codeSize) {
    CodeSize.small => 20.0,
    CodeSize.medium => 26.0,
    CodeSize.large => 32.0,
    CodeSize.xlarge => 38.0,
  };
  return SigilStyle(
    cardRadius: corner,
    controlRadius: (corner - 4).clamp(4.0, 18.0),
    dialogRadius: corner + 4,
    cardPadding: padding,
    listGap: gap,
    minTileHeight: tile,
    codeFontFamily: codeFontFamily(appearance.codeFont),
    codeSize: code,
    showRings: appearance.showRings,
    motion: appearance.reduceMotion,
    borderWidth: appearance.themeMode == AppThemeMode.contrast ? 1.5 : 1.0,
  );
}

/// Bundled fallback fonts for scripts the UI fonts do not cover.
/// NotoSansArabic is bundled so Arabic renders on every platform,
/// including web builds where the CSP blocks CDN font downloads.
/// CJK relies on system font fallback (desktop/mobile only, see README).
const scriptFontFallback = ['NotoSansArabic'];

class AppTheme {
  static ThemeData get dark => build(const AppearanceSettings());

  static ThemeData build(
    AppearanceSettings appearance, {
    Brightness platform = Brightness.dark,
    String? fontOverride,
  }) {
    final palette = sigilPalette(appearance, platform: platform);
    final style = sigilStyleFor(appearance);
    final light = !palette.bright;
    final base = light
        ? ThemeData.light(useMaterial3: true)
        : ThemeData.dark(useMaterial3: true);
    final family = fontOverride ?? uiFontFamily(appearance.uiFont);
    final text = base.textTheme.apply(
      fontFamily: family,
      fontFamilyFallback: scriptFontFallback,
      bodyColor: palette.paper,
      displayColor: palette.paper,
    );
    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(style.controlRadius),
    );
    return base.copyWith(
      brightness: light ? Brightness.light : Brightness.dark,
      scaffoldBackgroundColor: palette.ink,
      extensions: [palette, style],
      colorScheme:
          (light
                  ? ColorScheme.light(
                      surface: palette.ink,
                      onSurface: palette.paper,
                      primary: palette.accent,
                      onPrimary: palette.accentInk,
                      secondary: palette.mist,
                      onSecondary: palette.ink,
                      error: palette.danger,
                      outline: palette.line,
                      surfaceContainerHighest: palette.raised,
                    )
                  : ColorScheme.dark(
                      surface: palette.ink,
                      onSurface: palette.paper,
                      primary: palette.accent,
                      onPrimary: palette.accentInk,
                      secondary: palette.mist,
                      onSecondary: palette.ink,
                      error: palette.danger,
                      outline: palette.line,
                      surfaceContainerHighest: palette.raised,
                    ))
              .copyWith(surface: palette.ink),
      textTheme: text.copyWith(
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(
          color: palette.paperSoft,
          height: 1.45,
        ),
        bodySmall: text.bodySmall?.copyWith(color: palette.mist, height: 1.4),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.accent
                : palette.raised,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? palette.accentInk
                : palette.paperSoft,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: palette.line, width: style.borderWidth),
          ),
        ),
      ),
      visualDensity: switch (appearance.density) {
        AppDensity.compact => VisualDensity.compact,
        AppDensity.comfortable => VisualDensity.standard,
        AppDensity.spacious => VisualDensity.comfortable,
      },
      appBarTheme: AppBarTheme(
        backgroundColor: palette.ink,
        foregroundColor: palette.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        titleTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: palette.paper,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.raised,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.cardRadius),
          side: BorderSide(color: palette.line, width: style.borderWidth),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.raised,
        labelStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          color: palette.mist,
        ),
        hintStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          color: palette.mist,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(style.controlRadius),
          borderSide: BorderSide(color: palette.line, width: style.borderWidth),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(style.controlRadius),
          borderSide: BorderSide(color: palette.line, width: style.borderWidth),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(style.controlRadius),
          borderSide: BorderSide(color: palette.accent),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.accent,
          foregroundColor: palette.accentInk,
          textStyle: TextStyle(
            fontFamily: family,
            fontFamilyFallback: scriptFontFallback,
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size.fromHeight(48),
          shape: controlShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.paper,
          side: BorderSide(color: palette.line, width: style.borderWidth),
          minimumSize: const Size.fromHeight(48),
          shape: controlShape,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.hover,
        contentTextStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          color: palette.paper,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(
        color: palette.line,
        thickness: style.borderWidth,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: palette.mist,
        textColor: palette.paper,
        minTileHeight: style.minTileHeight,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: palette.accent),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.dialogRadius),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: palette.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.controlRadius),
          side: BorderSide(color: palette.line, width: style.borderWidth),
        ),
        labelTextStyle: WidgetStateProperty.all(
          TextStyle(
            fontFamily: family,
            fontFamilyFallback: scriptFontFallback,
            color: palette.paper,
            fontSize: 14,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: palette.raised,
        selectedColor: palette.accent.withValues(alpha: 0.16),
        side: BorderSide(color: palette.line, width: style.borderWidth),
        labelStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          color: palette.paper,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: palette.hover,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: palette.line, width: style.borderWidth),
        ),
        textStyle: TextStyle(
          fontFamily: family,
          fontFamilyFallback: scriptFontFallback,
          color: palette.paper,
          fontSize: 12,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(palette.line),
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(6),
      ),
      focusColor: palette.accent.withValues(alpha: 0.14),
      hoverColor: palette.hover,
      splashFactory: InkSparkle.splashFactory,
      highlightColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeThroughTransitionsBuilder(),
          TargetPlatform.iOS: FadeThroughTransitionsBuilder(),
          TargetPlatform.linux: FadeThroughTransitionsBuilder(),
          TargetPlatform.macOS: FadeThroughTransitionsBuilder(),
          TargetPlatform.windows: FadeThroughTransitionsBuilder(),
        },
      ),
    );
  }
}

class FadeThroughTransitionsBuilder extends PageTransitionsBuilder {
  const FadeThroughTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (reducedMotionOf(context)) return child;
    return FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    );
  }
}

class AppTokens {
  static const double cardRadius = 18;
  static const double controlRadius = 14;
  static const double spacing = 14;
  static const Duration fast = Duration(milliseconds: 180);
}

bool reducedMotionOf(BuildContext context) {
  final style = Theme.of(context).extension<SigilStyle>();
  if (style != null) {
    if (style.motion == MotionOverride.on) return true;
    if (style.motion == MotionOverride.off) return false;
  }
  return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
}

Color issuerColor(String seed) {
  const hues = [18.0, 32.0, 152.0, 174.0, 200.0, 262.0, 330.0];
  var hash = 0;
  for (final unit in seed.codeUnits) {
    hash = (hash * 33 + unit) & 0x7fffffff;
  }
  return HSLColor.fromAHSL(1, hues[hash % hues.length], 0.46, 0.62).toColor();
}
