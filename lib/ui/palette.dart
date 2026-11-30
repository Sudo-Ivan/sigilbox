import 'dart:math' as math show pow;

import 'package:material_ui/material_ui.dart';
import 'package:sigilbox/models/appearance.dart';

class SigilPalette extends ThemeExtension<SigilPalette> {
  const SigilPalette({
    required this.ink,
    required this.raised,
    required this.hover,
    required this.line,
    required this.mist,
    required this.paper,
    required this.paperSoft,
    required this.accent,
    required this.accentInk,
    required this.accentDeep,
    required this.danger,
    required this.success,
    required this.glowAlpha,
    required this.bright,
    required this.accentAdjusted,
  });

  final Color ink;
  final Color raised;
  final Color hover;
  final Color line;
  final Color mist;
  final Color paper;
  final Color paperSoft;
  final Color accent;
  final Color accentInk;
  final Color accentDeep;
  final Color danger;
  final Color success;
  final double glowAlpha;

  /// true when the theme surface is dark
  final bool bright;

  /// true when a custom accent had to be adjusted for readability
  final bool accentAdjusted;

  @override
  SigilPalette copyWith({
    Color? ink,
    Color? raised,
    Color? hover,
    Color? line,
    Color? mist,
    Color? paper,
    Color? paperSoft,
    Color? accent,
    Color? accentInk,
    Color? accentDeep,
    Color? danger,
    Color? success,
    double? glowAlpha,
    bool? bright,
    bool? accentAdjusted,
  }) {
    return SigilPalette(
      ink: ink ?? this.ink,
      raised: raised ?? this.raised,
      hover: hover ?? this.hover,
      line: line ?? this.line,
      mist: mist ?? this.mist,
      paper: paper ?? this.paper,
      paperSoft: paperSoft ?? this.paperSoft,
      accent: accent ?? this.accent,
      accentInk: accentInk ?? this.accentInk,
      accentDeep: accentDeep ?? this.accentDeep,
      danger: danger ?? this.danger,
      success: success ?? this.success,
      glowAlpha: glowAlpha ?? this.glowAlpha,
      bright: bright ?? this.bright,
      accentAdjusted: accentAdjusted ?? this.accentAdjusted,
    );
  }

  @override
  SigilPalette lerp(SigilPalette other, double t) {
    Color lerpColor(Color a, Color b) => Color.lerp(a, b, t)!;
    return SigilPalette(
      ink: lerpColor(ink, other.ink),
      raised: lerpColor(raised, other.raised),
      hover: lerpColor(hover, other.hover),
      line: lerpColor(line, other.line),
      mist: lerpColor(mist, other.mist),
      paper: lerpColor(paper, other.paper),
      paperSoft: lerpColor(paperSoft, other.paperSoft),
      accent: lerpColor(accent, other.accent),
      accentInk: lerpColor(accentInk, other.accentInk),
      accentDeep: lerpColor(accentDeep, other.accentDeep),
      danger: lerpColor(danger, other.danger),
      success: lerpColor(success, other.success),
      glowAlpha: glowAlpha + (other.glowAlpha - glowAlpha) * t,
      bright: t < 0.5 ? bright : other.bright,
      accentAdjusted: t < 0.5 ? accentAdjusted : other.accentAdjusted,
    );
  }
}

extension PaletteAccess on BuildContext {
  SigilPalette get palette {
    // falls back to the default dark copper palette so bare test harnesses
    // and out-of-theme widgets keep working unchanged
    return Theme.of(this).extension<SigilPalette>() ??
        sigilPalette(const AppearanceSettings());
  }
}

double relativeLuminance(Color color) {
  double channel(double c) {
    return c <= 0.03928
        ? c / 12.92
        : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrastRatio(Color a, Color b) {
  final la = relativeLuminance(a);
  final lb = relativeLuminance(b);
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

Color _withLightness(Color color, double lightness) {
  final hsl = HSLColor.fromColor(color);
  return hsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
}

double _lightness(Color color) => HSLColor.fromColor(color).lightness;

({Color color, bool adjusted}) accentOnSurface(
  Color accent,
  Color surface,
  bool darkSurface,
) {
  const target = 3.0;
  if (contrastRatio(accent, surface) >= target) {
    return (color: accent, adjusted: false);
  }
  var best = accent;
  if (darkSurface) {
    for (var step = 1; step <= 70; step++) {
      final lightness = _lightness(accent) + step * 0.01;
      final candidate = _withLightness(accent, lightness);
      if (contrastRatio(candidate, surface) >= target) {
        return (color: candidate, adjusted: true);
      }
      best = candidate;
    }
  } else {
    for (var step = 1; step <= 70; step++) {
      final lightness = _lightness(accent) - step * 0.01;
      final candidate = _withLightness(accent, lightness);
      if (contrastRatio(candidate, surface) >= target) {
        return (color: candidate, adjusted: true);
      }
      best = candidate;
    }
  }
  return (color: best, adjusted: true);
}

Color accentInkFor(Color accent) {
  const black = Color(0xFF121214);
  const white = Color(0xFFFAFAFA);
  return contrastRatio(black, accent) >= contrastRatio(white, accent)
      ? black
      : white;
}

Color accentDeepFor(Color accent, bool darkSurface) {
  final hsl = HSLColor.fromColor(accent);
  if (darkSurface) {
    return hsl
        .withLightness(0.10)
        .withSaturation(hsl.saturation * 0.8)
        .toColor();
  }
  return hsl.withLightness(0.22).withSaturation(hsl.saturation * 0.8).toColor();
}

class _Surfaces {
  const _Surfaces(
    this.ink,
    this.raised,
    this.hover,
    this.line,
    this.mist,
    this.paper,
    this.paperSoft,
    this.danger,
    this.success,
    this.glowAlpha,
    this.dark,
  );

  final Color ink;
  final Color raised;
  final Color hover;
  final Color line;
  final Color mist;
  final Color paper;
  final Color paperSoft;
  final Color danger;
  final Color success;
  final double glowAlpha;
  final bool dark;
}

const _surfaces = {
  AppThemeMode.sigilDark: _Surfaces(
    Color(0xFF0A0A0B),
    Color(0xFF16161A),
    Color(0xFF1E1E24),
    Color(0xFF26262C),
    Color(0xFFA1A1AA),
    Color(0xFFFAFAFA),
    Color(0xFFF4F4F5),
    Color(0xFFE5484D),
    Color(0xFF5FBF7A),
    0.10,
    true,
  ),
  AppThemeMode.amoled: _Surfaces(
    Color(0xFF000000),
    Color(0xFF111114),
    Color(0xFF1A1A1F),
    Color(0xFF232329),
    Color(0xFFA6A6AE),
    Color(0xFFFAFAFA),
    Color(0xFFF4F4F5),
    Color(0xFFE5484D),
    Color(0xFF5FBF7A),
    0.08,
    true,
  ),
  AppThemeMode.paperLight: _Surfaces(
    Color(0xFFF2F1ED),
    Color(0xFFFFFFFF),
    Color(0xFFE9E8E3),
    Color(0xFFD8D6CF),
    Color(0xFF565660),
    Color(0xFF1B1B1F),
    Color(0xFF2A2A30),
    Color(0xFFC62F35),
    Color(0xFF2E7D42),
    0.0,
    false,
  ),
  AppThemeMode.dusk: _Surfaces(
    Color(0xFF0E131B),
    Color(0xFF161D29),
    Color(0xFF1D2635),
    Color(0xFF273142),
    Color(0xFF9FA9BB),
    Color(0xFFF2F5FA),
    Color(0xFFE6EBF2),
    Color(0xFFE5484D),
    Color(0xFF5FBF7A),
    0.10,
    true,
  ),
  AppThemeMode.contrast: _Surfaces(
    Color(0xFF000000),
    Color(0xFF101010),
    Color(0xFF1C1C1C),
    Color(0xFF8A8A8A),
    Color(0xFFE0E0E0),
    Color(0xFFFFFFFF),
    Color(0xFFF5F5F5),
    Color(0xFFFF5C60),
    Color(0xFF6FE38E),
    0.0,
    true,
  ),
};

/// Resolves system mode into a concrete light or dark mode.
AppThemeMode resolveMode(AppThemeMode mode, Brightness platform) {
  if (mode != AppThemeMode.system) return mode;
  return platform == Brightness.light
      ? AppThemeMode.paperLight
      : AppThemeMode.sigilDark;
}

SigilPalette sigilPalette(
  AppearanceSettings appearance, {
  Brightness platform = Brightness.dark,
}) {
  final mode = resolveMode(appearance.themeMode, platform);
  final surfaces = _surfaces[mode] ?? _surfaces[AppThemeMode.sigilDark]!;
  final dark = surfaces.dark;
  final base = appearance.customAccent != null
      ? Color(appearance.customAccent!)
      : accentColors[appearance.accent]!;
  final result = accentOnSurface(base, surfaces.ink, dark);
  final accent = result.color;
  final adjusted = result.adjusted;
  return SigilPalette(
    ink: surfaces.ink,
    raised: surfaces.raised,
    hover: surfaces.hover,
    line: surfaces.line,
    mist: surfaces.mist,
    paper: surfaces.paper,
    paperSoft: surfaces.paperSoft,
    accent: accent,
    accentInk: accentInkFor(accent),
    accentDeep: accentDeepFor(accent, dark),
    danger: surfaces.danger,
    success: surfaces.success,
    glowAlpha: surfaces.glowAlpha,
    bright: dark,
    accentAdjusted: adjusted,
  );
}
