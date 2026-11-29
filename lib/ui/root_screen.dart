import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/disguise.dart';
import 'package:sigilbox/ui/lock_screen.dart';
import 'package:sigilbox/ui/setup_screen.dart';
import 'package:sigilbox/ui/vault_screen.dart';

class RootScreen extends StatelessWidget {
  const RootScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    switch (controller.session) {
      case Session.loading:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case Session.setup:
        return const SetupScreen();
      case Session.locked:
        if (controller.settings.launcher == LauncherStyle.calculator) {
          return CalculatorView(
            acceptSecret: true,
            onSecret: (secret) => _secret(controller, secret),
          );
        }
        if (controller.settings.launcher == LauncherStyle.calendar) {
          return CalendarView(
            acceptSecret: true,
            onSecret: (secret) => _secret(controller, secret),
          );
        }
        return const LockScreen();
      case Session.duress:
        final style = controller.settings.launcher == LauncherStyle.sigil
            ? controller.settings.duressScreen
            : controller.settings.launcher;
        if (style == LauncherStyle.calendar) {
          return const CalendarView(acceptSecret: false);
        }
        return const CalculatorView(acceptSecret: false);
      case Session.unlocked:
        return const VaultScreen();
      case Session.recover:
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const BrandMark(size: 72),
                  const SizedBox(height: 16),
                  Text(
                    controller.lastError ?? 'The vault could not be opened',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SetupScreen(restore: true),
                      ),
                    ),
                    child: const Text('Start over from a backup'),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }

  Future<bool> _secret(VaultController controller, String secret) async {
    var result = await controller.unlock(secret);
    if (result == UnlockResult.needsHardware &&
        PlatformGuard.supportsHardwareKey) {
      result = await controller.unlock(secret, touchHardware: true);
    }
    return result == UnlockResult.ok || result == UnlockResult.duress;
  }
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset('assets/brand/mark.png', width: size, height: size),
    );
  }
}
