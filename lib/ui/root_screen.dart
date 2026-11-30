import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/disguise.dart';
import 'package:sigilbox/ui/lock_screen.dart';
import 'package:sigilbox/ui/setup_screen.dart';
import 'package:sigilbox/ui/vault_screen.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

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
                    controller.lastError?.resolve(context.l10n) ??
                        context.l10n.vaultOpenError,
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
                    child: Text(context.l10n.startFreshFromBackup),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => _startFresh(context, controller),
                    child: Text(context.l10n.startFresh),
                  ),
                ],
              ),
            ),
          ),
        );
    }
  }

  Future<void> _startFresh(
    BuildContext context,
    VaultController controller,
  ) async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.startFreshTitle),
        content: Text(context.l10n.vaultBrokenBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.l10n.startFreshDelete),
          ),
        ],
      ),
    );
    if (sure == true) await controller.startFresh();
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
