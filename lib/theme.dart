import 'package:material_ui/material_ui.dart';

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

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final text = base.textTheme.apply(
      fontFamily: 'Inter',
      bodyColor: AppColors.paper,
      displayColor: AppColors.paper,
    );
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.ink,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.ink,
        onSurface: AppColors.paper,
        primary: AppColors.copper,
        onPrimary: AppColors.copperDeep,
        secondary: AppColors.mist,
        onSecondary: AppColors.ink,
        error: AppColors.danger,
        outline: AppColors.line,
        surfaceContainerHighest: AppColors.raised,
      ),
      textTheme: text.copyWith(
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
        ),
        titleMedium: text.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: text.bodyMedium?.copyWith(
          color: AppColors.paperSoft,
          height: 1.45,
        ),
        bodySmall: text.bodySmall?.copyWith(color: AppColors.mist, height: 1.4),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ink,
        foregroundColor: AppColors.paper,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Inter',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.paper,
          letterSpacing: -0.3,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.raised,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.raised,
        labelStyle: const TextStyle(fontFamily: 'Inter', color: AppColors.mist),
        hintStyle: const TextStyle(fontFamily: 'Inter', color: AppColors.mist),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.copper),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.copper,
          foregroundColor: AppColors.copperDeep,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.paper,
          side: const BorderSide(color: AppColors.line),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.hover,
        contentTextStyle: const TextStyle(
          fontFamily: 'Inter',
          color: AppColors.paper,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.line,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: AppColors.mist,
        textColor: AppColors.paper,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.copper,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.raised,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.raised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.line),
        ),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.paper,
            fontSize: 14,
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: AppColors.raised,
        selectedColor: AppColors.copper.withValues(alpha: 0.16),
        side: const BorderSide(color: AppColors.line),
        labelStyle: const TextStyle(
          fontFamily: 'Inter',
          color: AppColors.paper,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.hover,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          color: AppColors.paper,
          fontSize: 12,
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStateProperty.all(AppColors.line),
        radius: const Radius.circular(8),
        thickness: WidgetStateProperty.all(6),
      ),
      focusColor: AppColors.copper.withValues(alpha: 0.14),
      hoverColor: AppColors.hover,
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
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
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

Color issuerColor(String seed) {
  const hues = [18.0, 32.0, 152.0, 174.0, 200.0, 262.0, 330.0];
  var hash = 0;
  for (final unit in seed.codeUnits) {
    hash = (hash * 33 + unit) & 0x7fffffff;
  }
  return HSLColor.fromAHSL(1, hues[hash % hues.length], 0.46, 0.62).toColor();
}
