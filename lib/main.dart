import 'dart:async';
import 'dart:ui';

import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/services/desktop_tray.dart';
import 'package:sigilbox/services/error_sink.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/root_screen.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();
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
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _controller.boot();
    DesktopTray.attach(_controller);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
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
    return ChangeNotifierProvider.value(
      value: _controller,
      child: MaterialApp(
        title: appName,
        theme: AppTheme.dark,
        debugShowCheckedModeBanner: false,
        home: Stack(
          children: [
            const RootScreen(),
            if (_covered) const ColoredBox(color: AppColors.ink),
          ],
        ),
      ),
    );
  }
}
