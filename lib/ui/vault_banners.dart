import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';

class SaveFailedBanner extends StatelessWidget {
  const SaveFailedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: palette.raised,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_outlined, size: 18, color: palette.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              VaultController.saveFailedMessage.resolve(context.l10n),
              style: const TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            onPressed: controller.retrySave,
            child: Text(context.l10n.retry),
          ),
        ],
      ),
    );
  }
}

class BackupFailedBanner extends StatelessWidget {
  const BackupFailedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.read<VaultController>();
    final backup = controller.backup;
    return ListenableBuilder(
      listenable: backup,
      builder: (context, _) {
        if (backup.consecutiveFailures < 3) return const SizedBox.shrink();
        return Container(
          margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: palette.raised,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: palette.accent.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Icon(Icons.backup_outlined, size: 18, color: palette.accent),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  context.l10n.backupFailing(
                    backup.describeError(context.l10n),
                  ),
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: backup.backupNow,
                child: Text(context.l10n.retry),
              ),
            ],
          ),
        );
      },
    );
  }
}
