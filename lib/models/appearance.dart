import 'dart:ui';

enum AppThemeMode { sigilDark, amoled, paperLight, dusk, contrast, system }

enum AccentPreset {
  copper,
  amber,
  rose,
  violet,
  indigo,
  azure,
  teal,
  green,
  lime,
  graphite,
}

enum UiFont { inter, atkinson, plex, system }

enum CodeFont { inherit, jetbrainsMono, plexMono }

enum AppDensity { compact, comfortable, spacious }

enum CodeSize { small, medium, large, xlarge }

enum CornerStyle { sharp, rounded, round }

enum MotionOverride { system, on, off }

const themeModeLabels = {
  AppThemeMode.sigilDark: 'Sigil dark',
  AppThemeMode.amoled: 'Amoled black',
  AppThemeMode.paperLight: 'Paper light',
  AppThemeMode.dusk: 'Dusk',
  AppThemeMode.contrast: 'High contrast',
  AppThemeMode.system: 'System',
};

const accentLabels = {
  AccentPreset.copper: 'Copper',
  AccentPreset.amber: 'Amber',
  AccentPreset.rose: 'Rose',
  AccentPreset.violet: 'Violet',
  AccentPreset.indigo: 'Indigo',
  AccentPreset.azure: 'Azure',
  AccentPreset.teal: 'Teal',
  AccentPreset.green: 'Green',
  AccentPreset.lime: 'Lime',
  AccentPreset.graphite: 'Graphite',
};

const accentColors = {
  AccentPreset.copper: Color(0xFFD7A15E),
  AccentPreset.amber: Color(0xFFE5B545),
  AccentPreset.rose: Color(0xFFE58FA8),
  AccentPreset.violet: Color(0xFFB89AEF),
  AccentPreset.indigo: Color(0xFF9AA5F0),
  AccentPreset.azure: Color(0xFF6FB7EE),
  AccentPreset.teal: Color(0xFF5BC5B8),
  AccentPreset.green: Color(0xFF7CC38A),
  AccentPreset.lime: Color(0xFFB5CC58),
  AccentPreset.graphite: Color(0xFF9AA0AA),
};

const uiFontLabels = {
  UiFont.inter: 'Inter',
  UiFont.atkinson: 'Atkinson Hyperlegible',
  UiFont.plex: 'IBM Plex Sans',
  UiFont.system: 'System default',
};

const codeFontLabels = {
  CodeFont.inherit: 'Same as the interface',
  CodeFont.jetbrainsMono: 'JetBrains Mono',
  CodeFont.plexMono: 'IBM Plex Mono',
};

const densityLabels = {
  AppDensity.compact: 'Compact',
  AppDensity.comfortable: 'Comfortable',
  AppDensity.spacious: 'Spacious',
};

const codeSizeLabels = {
  CodeSize.small: 'Small',
  CodeSize.medium: 'Medium',
  CodeSize.large: 'Large',
  CodeSize.xlarge: 'Extra large',
};

const cornerLabels = {
  CornerStyle.sharp: 'Sharp',
  CornerStyle.rounded: 'Rounded',
  CornerStyle.round: 'Round',
};

const motionLabels = {
  MotionOverride.system: 'System',
  MotionOverride.on: 'Reduce',
  MotionOverride.off: 'Full',
};

class AppearanceSettings {
  const AppearanceSettings({
    this.themeMode = AppThemeMode.sigilDark,
    this.accent = AccentPreset.copper,
    this.customAccent,
    this.uiFont = UiFont.inter,
    this.codeFont = CodeFont.inherit,
    this.textScale = 1.0,
    this.density = AppDensity.comfortable,
    this.codeSize = CodeSize.medium,
    this.cornerStyle = CornerStyle.rounded,
    this.showRings = true,
    this.reduceMotion = MotionOverride.system,
    this.language,
  });

  final AppThemeMode themeMode;
  final AccentPreset accent;
  final int? customAccent;
  final UiFont uiFont;
  final CodeFont codeFont;
  final double textScale;
  final AppDensity density;
  final CodeSize codeSize;
  final CornerStyle cornerStyle;
  final bool showRings;
  final MotionOverride reduceMotion;

  /// Language tag like 'es', or null to follow the system locale.
  final String? language;

  static const minTextScale = 0.85;
  static const maxTextScale = 1.5;
  static const maxTotalScale = 2.0;

  bool get usesCustomAccent => customAccent != null;

  AppearanceSettings copyWith({
    AppThemeMode? themeMode,
    AccentPreset? accent,
    int? Function()? customAccent,
    UiFont? uiFont,
    CodeFont? codeFont,
    double? textScale,
    AppDensity? density,
    CodeSize? codeSize,
    CornerStyle? cornerStyle,
    bool? showRings,
    MotionOverride? reduceMotion,
    String? Function()? language,
  }) {
    return AppearanceSettings(
      themeMode: themeMode ?? this.themeMode,
      accent: accent ?? this.accent,
      customAccent: customAccent != null ? customAccent() : this.customAccent,
      uiFont: uiFont ?? this.uiFont,
      codeFont: codeFont ?? this.codeFont,
      textScale: textScale ?? this.textScale,
      density: density ?? this.density,
      codeSize: codeSize ?? this.codeSize,
      cornerStyle: cornerStyle ?? this.cornerStyle,
      showRings: showRings ?? this.showRings,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      language: language != null ? language() : this.language,
    );
  }

  double clampedTextScale(double osScale) {
    final wanted = textScale.clamp(minTextScale, maxTextScale);
    if (osScale <= 0) return wanted;
    final total = osScale * wanted;
    if (total <= maxTotalScale) return wanted;
    return (maxTotalScale / osScale).clamp(minTextScale, maxTextScale);
  }

  Map<String, Object?> toPrefs() => {
    'themeMode': themeMode.name,
    'accent': accent.name,
    'customAccent': customAccent,
    'uiFont': uiFont.name,
    'codeFont': codeFont.name,
    'textScale': textScale,
    'density': density.name,
    'codeSize': codeSize.name,
    'cornerStyle': cornerStyle.name,
    'showRings': showRings,
    'reduceMotion': reduceMotion.name,
    'language': language,
  };

  static T _enum<T extends Enum>(List<T> values, Object? raw, T fallback) {
    for (final value in values) {
      if (value.name == raw) return value;
    }
    return fallback;
  }

  static AppearanceSettings fromPrefs(Map<String, Object?> prefs) {
    double scale = 1.0;
    final rawScale = prefs['textScale'];
    if (rawScale is num && rawScale.isFinite) {
      scale = rawScale.toDouble().clamp(minTextScale, maxTextScale);
    }
    int? custom;
    final rawCustom = prefs['customAccent'];
    if (rawCustom is num && rawCustom.isFinite) {
      final value = rawCustom.toInt();
      if (value >= 0 && value <= 0xFFFFFFFF) custom = value;
    }
    return AppearanceSettings(
      themeMode: _enum(
        AppThemeMode.values,
        prefs['themeMode'],
        AppThemeMode.sigilDark,
      ),
      accent: _enum(AccentPreset.values, prefs['accent'], AccentPreset.copper),
      customAccent: custom,
      uiFont: _enum(UiFont.values, prefs['uiFont'], UiFont.inter),
      codeFont: _enum(CodeFont.values, prefs['codeFont'], CodeFont.inherit),
      textScale: scale,
      density: _enum(
        AppDensity.values,
        prefs['density'],
        AppDensity.comfortable,
      ),
      codeSize: _enum(CodeSize.values, prefs['codeSize'], CodeSize.medium),
      cornerStyle: _enum(
        CornerStyle.values,
        prefs['cornerStyle'],
        CornerStyle.rounded,
      ),
      showRings: prefs['showRings'] != false,
      reduceMotion: _enum(
        MotionOverride.values,
        prefs['reduceMotion'],
        MotionOverride.system,
      ),
      language: () {
        final raw = prefs['language'];
        if (raw is String && raw.isNotEmpty) return raw;
        return null;
      }(),
    );
  }
}
