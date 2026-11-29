import 'package:cryptography_flutter/cryptography_flutter.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/services/desktop_tray.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/root_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // ignore: deprecated_member_use
  FlutterCryptography.enable();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  runApp(const SigilboxApp());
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
