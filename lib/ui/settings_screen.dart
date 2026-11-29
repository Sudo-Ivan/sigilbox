import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/theme.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/sync_screen.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<VaultController>();
    final settings = controller.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageFrame(
        maxWidth: 640,
        child: ListView(
          children: [
            const _Header('Lock'),
            ListTile(
              title: const Text('Change passphrase'),
              subtitle: Text(
                controller.factor == 'none'
                    ? 'None set'
                    : controller.factor == 'pin'
                    ? 'PIN'
                    : 'Password',
              ),
              onTap: () => _changePassphrase(context),
            ),
            if (!controller.webNeedsPassphrase && controller.hasPassphrase)
              ListTile(
                title: const Text('Remove passphrase'),
                onTap: () => _removePassphrase(context),
              ),
            SwitchListTile(
              title: const Text('Biometric unlock'),
              subtitle: Text(
                controller.hasHardware
                    ? 'Turn the hardware key off before using biometrics'
                    : controller.biometricAvailable
                    ? 'Stores a vault key in secure storage'
                    : 'No biometrics on this device',
              ),
              value: settings.biometric && !controller.hasHardware,
              onChanged:
                  controller.biometricAvailable && !controller.hasHardware
                  ? (value) => controller.updateSettings(
                      settings.copyWith(biometric: value),
                    )
                  : null,
            ),
            ListTile(
              title: const Text('Auto lock'),
              subtitle: Text(autoLockLabel(settings.autoLock)),
              onTap: () => _pick<AutoLock>(
                context,
                'Auto lock',
                AutoLock.values,
                settings.autoLock,
                autoLockLabel,
                (value) => controller.updateSettings(
                  settings.copyWith(autoLock: value),
                ),
              ),
            ),
            const _Header('Privacy'),
            SwitchListTile(
              title: const Text('Block screenshots'),
              subtitle: Text(
                PlatformGuard.supportsSecureFlag
                    ? 'Android blocks screenshots and screen recording'
                    : 'Android only. Other platforms cover codes in the app switcher',
              ),
              value: settings.blockScreenshots,
              onChanged: (value) => controller.updateSettings(
                settings.copyWith(blockScreenshots: value),
              ),
            ),
            ListTile(
              title: const Text('Clear clipboard'),
              subtitle: Text(clipboardLabel(settings.clipboard)),
              onTap: () => _pick<ClipboardPolicy>(
                context,
                'Clear clipboard',
                ClipboardPolicy.values,
                settings.clipboard,
                clipboardLabel,
                (value) => controller.updateSettings(
                  settings.copyWith(clipboard: value),
                ),
              ),
            ),
            SwitchListTile(
              title: const Text('Hide codes until tap'),
              value: settings.hideCodes,
              onChanged: (value) => controller.updateSettings(
                settings.copyWith(hideCodes: value),
              ),
            ),
            SwitchListTile(
              title: const Text('Steam confirmation alerts'),
              subtitle: const Text(
                'Notifies while the vault is unlocked. Checks stop when it locks.',
              ),
              value: settings.confirmAlerts,
              onChanged: (value) => controller.updateSettings(
                settings.copyWith(confirmAlerts: value),
              ),
            ),
            SwitchListTile(
              title: const Text('Keep the screen awake'),
              subtitle: const Text('While Sigilbox is open'),
              value: settings.keepAwake,
              onChanged: (value) => controller.updateSettings(
                settings.copyWith(keepAwake: value),
              ),
            ),
            const _Header('Hardware key'),
            ListTile(
              title: Text(
                controller.hasHardware
                    ? 'Replace hardware key'
                    : 'Enroll a hardware key',
              ),
              subtitle: Text(
                PlatformGuard.supportsHardwareKey
                    ? 'YubiKey HMAC-SHA1 on slot 2, over USB or NFC, in addition to the PIN or password'
                    : 'USB on Linux and Android. NFC on Android and iOS',
              ),
              onTap: PlatformGuard.supportsHardwareKey
                  ? () => _hardware(context, enroll: true)
                  : null,
            ),
            if (controller.hasHardware)
              ListTile(
                title: const Text('Remove hardware key'),
                onTap: () => _hardware(context, enroll: false),
              ),
            const _Header('Disguise'),
            ListTile(
              title: const Text('Launcher icon'),
              subtitle: Text(
                '${launcherLabel(settings.launcher)}. Home screen updates can take a moment',
              ),
              onTap: () => _launcher(context),
            ),
            ListTile(
              title: const Text('Duress screen'),
              subtitle: Text(launcherLabel(settings.duressScreen)),
              onTap: () => _pick<LauncherStyle>(
                context,
                'Duress screen',
                const [LauncherStyle.calculator, LauncherStyle.calendar],
                settings.duressScreen,
                launcherLabel,
                (value) => controller.updateSettings(
                  settings.copyWith(duressScreen: value),
                ),
              ),
            ),
            ListTile(
              title: Text(
                controller.hasDuress ? 'Change duress PIN' : 'Set duress PIN',
              ),
              subtitle: const Text(
                'Opens the disguise and does not show codes',
              ),
              onTap: () => _duress(context),
            ),
            if (controller.hasDuress)
              SwitchListTile(
                title: const Text('Duress PIN wipes the vault'),
                subtitle: const Text(
                  'The disguise stays. Restore only from a backup',
                ),
                value: settings.duressWipe,
                onChanged: (value) => _wipeToggle(context, value),
              ),
            if (controller.hasDuress)
              ListTile(
                title: const Text('Remove duress PIN'),
                onTap: () => controller.clearDuress(),
              ),
            const _Header('Sync'),
            ListTile(
              title: const Text('Sync'),
              subtitle: Text(
                kIsWeb
                    ? 'Not available in the browser'
                    : !controller.syncConfig.enabled
                    ? 'Off. Pair devices over your local network'
                    : (controller.syncServiceOrNull?.pending != null
                          ? 'Needs your attention'
                          : 'On. Devices pair over your local network'),
              ),
              onTap: kIsWeb
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const SyncScreen(),
                      ),
                    ),
            ),
            const _Header('Backup'),
            ListTile(
              title: const Text('Export encrypted backup'),
              onTap: () => _exportBackup(context),
            ),
            ListTile(
              title: const Text('Export seed file'),
              subtitle: const Text('Not encrypted. Confirm before saving'),
              onTap: () => _exportSeeds(context),
            ),
            ListTile(
              title: const Text('Import'),
              onTap: () async {
                final batch = await pickImport(context, controller);
                if (batch == null || !context.mounted) return;
                await commitImport(context, controller, batch);
              },
            ),
            const _Header('List'),
            ListTile(
              title: const Text('Sort'),
              subtitle: Text(sortLabel(settings.sort)),
              onTap: () => _pick<SortMode>(
                context,
                'Sort',
                SortMode.values,
                settings.sort,
                sortLabel,
                (value) =>
                    controller.updateSettings(settings.copyWith(sort: value)),
              ),
            ),
            const _Header('About'),
            const ListTile(
              title: Text(appName),
              subtitle: Text(
                'Version $appVersion. Apache License 2.0. Codes are generated on device.',
              ),
            ),
            const _Header('Vault'),
            ListTile(
              title: const Text(
                'Erase vault',
                style: TextStyle(color: AppColors.danger),
              ),
              subtitle: const Text(
                'Deletes every account and shows setup again',
              ),
              onTap: () => _erase(context),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick<T>(
    BuildContext context,
    String title,
    List<T> values,
    T current,
    String Function(T) label,
    Future<void> Function(T) onPick,
  ) async {
    final choice = await showModalBottomSheet<T>(
      context: context,
      backgroundColor: AppColors.raised,
      constraints: sheetConstraints,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final value in values)
              ListTile(
                title: Text(label(value)),
                trailing: value == current
                    ? const Icon(Icons.check, color: AppColors.copper)
                    : null,
                onTap: () => Navigator.pop(context, value),
              ),
          ],
        ),
      ),
    );
    if (choice != null) await onPick(choice);
  }

  Future<void> _changePassphrase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final factor = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.raised,
      constraints: sheetConstraints,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('PIN'),
              onTap: () => Navigator.pop(context, 'pin'),
            ),
            ListTile(
              title: const Text('Password'),
              onTap: () => Navigator.pop(context, 'password'),
            ),
          ],
        ),
      ),
    );
    if (factor == null || !context.mounted) return;
    String? current;
    if (controller.hasPassphrase) {
      current = await promptText(
        context: context,
        title: 'Current passphrase',
        label: 'Current',
      );
      if (current == null || !context.mounted) return;
    }
    final next = await promptText(
      context: context,
      title: factor == 'pin' ? 'New PIN' : 'New password',
      label: factor == 'pin' ? 'PIN' : 'Password',
      minLength: factor == 'pin' ? 6 : 8,
      note: factor == 'pin'
          ? 'A PIN can be guessed quickly by anyone who copies the vault file. A password or a hardware key is much stronger.'
          : null,
    );
    if (next == null || !context.mounted) return;
    final again = await promptText(
      context: context,
      title: 'Confirm',
      label: 'Repeat',
      minLength: factor == 'pin' ? 6 : 8,
    );
    if (again == null || !context.mounted) return;
    if (next != again) {
      _toast(context, 'Entries did not match');
      return;
    }
    final error = await controller.changePassphrase(current, next, factor);
    if (!context.mounted) return;
    _toast(context, error ?? 'Passphrase updated');
  }

  Future<void> _removePassphrase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final current = await promptText(
      context: context,
      title: 'Current passphrase',
      label: 'Current',
    );
    if (current == null || !context.mounted) return;
    final error = await controller.removePassphrase(current);
    if (!context.mounted) return;
    _toast(context, error ?? 'Passphrase removed');
  }

  Future<void> _launcher(BuildContext context) async {
    final controller = context.read<VaultController>();
    final choice = await showModalBottomSheet<LauncherStyle>(
      context: context,
      backgroundColor: AppColors.raised,
      constraints: sheetConstraints,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final style in LauncherStyle.values)
              ListTile(
                title: Text(launcherLabel(style)),
                onTap: () => Navigator.pop(context, style),
              ),
          ],
        ),
      ),
    );
    if (choice == null || !context.mounted) return;
    final error = await controller.setLauncher(choice);
    if (error != null && context.mounted) _toast(context, error);
  }

  Future<void> _hardware(BuildContext context, {required bool enroll}) async {
    final controller = context.read<VaultController>();
    final passphrase = await promptText(
      context: context,
      title: enroll ? 'Enroll hardware key' : 'Remove hardware key',
      label: 'Vault passphrase',
    );
    if (passphrase == null || !context.mounted) return;
    final error = enroll
        ? await controller.enrollHardware(passphrase)
        : await controller.clearHardware(passphrase);
    if (!context.mounted) return;
    _toast(
      context,
      error ?? (enroll ? 'Hardware key enrolled' : 'Hardware key removed'),
    );
  }

  Future<void> _duress(BuildContext context) async {
    final controller = context.read<VaultController>();
    final pin = await promptText(
      context: context,
      title: 'Duress PIN',
      label: '4 to 12 digits',
      minLength: 4,
    );
    if (pin == null || !context.mounted) return;
    final error = await controller.enableDuress(pin);
    if (!context.mounted) return;
    _toast(context, error ?? 'Duress PIN saved');
  }

  Future<void> _wipeToggle(BuildContext context, bool value) async {
    final controller = context.read<VaultController>();
    if (!value) {
      await controller.updateSettings(
        controller.settings.copyWith(duressWipe: false),
      );
      return;
    }
    final typed = await promptText(
      context: context,
      title: 'Confirm wipe',
      label: 'Type WIPE',
      obscure: false,
      minLength: 4,
    );
    if (!context.mounted) return;
    if (typed != 'WIPE') {
      _toast(context, 'Wipe was not enabled');
      return;
    }
    await controller.updateSettings(
      controller.settings.copyWith(duressWipe: true),
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final controller = context.read<VaultController>();
    final password = await promptText(
      context: context,
      title: 'Backup password',
      label: 'At least 8 characters',
      minLength: 8,
    );
    if (password == null || !context.mounted) return;
    final again = await promptText(
      context: context,
      title: 'Confirm backup password',
      label: 'Repeat',
      minLength: 8,
    );
    if (again == null || !context.mounted) return;
    if (password != again) {
      _toast(context, 'Passwords did not match');
      return;
    }
    final bytes = await controller.buildBackup(password);
    if (!context.mounted) return;
    final saved = await controller.saveFile('sigilbox-backup.sigilbox', bytes);
    if (!context.mounted) return;
    _toast(context, saved ? 'Backup saved' : 'Export cancelled');
  }

  Future<void> _exportSeeds(BuildContext context) async {
    final controller = context.read<VaultController>();
    final confirm = await promptText(
      context: context,
      title: 'Confirm export',
      label: controller.hasPassphrase ? 'Vault passphrase' : 'Type EXPORT',
      obscure: controller.hasPassphrase,
      minLength: controller.hasPassphrase ? 1 : 6,
    );
    if (confirm == null || !context.mounted) return;
    final ok = await controller.confirmPassphrase(confirm);
    if (!context.mounted) return;
    if (!ok) {
      _toast(context, 'Confirmation did not match');
      return;
    }
    final saved = await controller.saveFile(
      'sigilbox-seeds.json',
      controller.buildSeeds(),
    );
    if (!context.mounted) return;
    _toast(
      context,
      saved ? 'Seed file saved. It is not encrypted' : 'Export cancelled',
    );
  }

  Future<void> _erase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erase vault'),
        content: const Text(
          'This deletes every account on this device. Backups you already saved are not deleted. There is no undo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Erase',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final typed = await promptText(
      context: context,
      title: 'Confirm erase',
      label: controller.hasPassphrase ? 'Vault passphrase' : 'Type ERASE',
      obscure: controller.hasPassphrase,
      minLength: controller.hasPassphrase ? 1 : 5,
    );
    if (typed == null || !context.mounted) return;
    final error = await controller.eraseVault(typed);
    if (!context.mounted) return;
    if (error != null) {
      _toast(context, error);
      return;
    }
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.copper,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
