import 'dart:async';
import 'dart:ui';

import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/services/desktop_tray.dart';
import 'package:sigilbox/models/appearance.dart';
import 'package:sigilbox/services/error_sink.dart';
import 'package:sigilbox/state/appearance_controller.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/bridge_screen.dart';
import 'package:sigilbox/ui/root_screen.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
      unawaited(initializeDateFormatting());
      FlutterError.onError = (details) {
        ErrorSink.record(details.exception, code: 'flutter');
        FlutterError.presentError(details);
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        ErrorSink.record(error, code: 'platform');
        return true;
      };
      ErrorWidget.builder = (details) {
        if (!kReleaseMode) return ErrorWidget(details.exception);
        return const _ReleaseErrorView();
      };
      // ignore: deprecated_member_use
      FlutterCryptography.enable();
      SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
      runApp(const SigilboxApp());
    },
    (error, stack) {
      ErrorSink.record(error, code: 'zone');
    },
  );
}

class _ReleaseErrorView extends StatelessWidget {
  const _ReleaseErrorView();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF101418),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Text(
                    'Something went wrong',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Nothing was lost. Closing and reopening the app usually helps.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SigilboxApp extends StatefulWidget {
  const SigilboxApp({super.key});

  @override
  State<SigilboxApp> createState() => _SigilboxAppState();
}

class _SigilboxAppState extends State<SigilboxApp> with WidgetsBindingObserver {
  final _controller = VaultController();
  final _appearance = AppearanceController();
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _appearance.load();
    _controller.boot();
    DesktopTray.attach(_controller);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _appearance.dispose();
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (_appearance.settings.themeMode == AppThemeMode.system) {
      setState(() {});
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _controller.setVisible(
      state == AppLifecycleState.resumed || state == AppLifecycleState.inactive,
    );
    final background =
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden;
    if (background) {
      final hide = _controller.session == Session.unlocked;
      _controller.onBackground();
      if (hide) setState(() => _covered = true);
      return;
    }
    if (state == AppLifecycleState.resumed) {
      _controller.onForeground();
      if (_covered) setState(() => _covered = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _controller),
        ChangeNotifierProvider.value(value: _appearance),
      ],
      child: Builder(
        builder: (context) {
          final appearance = context.watch<AppearanceController>().settings;
          final platform = View.of(context)
              .platformDispatcher
              .platformBrightness;
          final appLocale =
              localeFromTag(appearance.language) ??
              View.of(context).platformDispatcher.locale;
          final theme = AppTheme.build(
            appearance,
            platform: platform,
            // Per-glyph fallback does not reach bundled fonts on web,
            // so Arabic needs Noto Sans Arabic as the primary family.
            fontOverride: appLocale.languageCode == 'ar'
                ? 'NotoSansArabic'
                : null,
          );
          return MaterialApp(
            title: appName,
            theme: theme,
            debugShowCheckedModeBanner: false,
            locale: localeFromTag(appearance.language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              _controller.l10nProvider = () => AppLocalizations.of(context);
              final query = MediaQuery.of(context);
              final osScale = query.textScaler.scale(1.0);
              final scale = appearance.clampedTextScale(osScale);
              final reduceMotion = appearance.reduceMotion;
              return MediaQuery(
                data: query.copyWith(
                  textScaler: TextScaler.linear(scale),
                  disableAnimations: switch (reduceMotion) {
                    MotionOverride.on => true,
                    MotionOverride.off => false,
                    MotionOverride.system => query.disableAnimations,
                  },
                ),
                child: Directionality(
                  textDirection: textDirectionForLocale(appLocale),
                  child: child ?? const SizedBox.shrink(),
                ),
              );
            },
            home: Builder(
              builder: (context) => Stack(
                children: [
                  const RootScreen(),
                  const BridgePromptWatcher(),
                  if (_covered) ColoredBox(color: context.palette.ink),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
