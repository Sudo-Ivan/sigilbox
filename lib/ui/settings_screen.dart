import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/auto_backup.dart';
import 'package:sigilbox/services/backup_sink.dart';
import 'package:sigilbox/services/platform_guard.dart';
import 'package:sigilbox/services/sandbox_status.dart';
import 'package:sigilbox/state/vault_controller.dart';
import 'package:sigilbox/ui/appearance_screen.dart';
import 'package:sigilbox/ui/palette.dart';
import 'package:sigilbox/ui/dialogs.dart';
import 'package:sigilbox/ui/frame.dart';
import 'package:sigilbox/ui/bridge_screen.dart';
import 'package:sigilbox/ui/sync_screen.dart';
import 'package:sigilbox/ui/widgets/app_dialog.dart';
import 'package:sigilbox/ui/widgets/pick_option.dart';
import 'package:sigilbox/ui/widgets/section_card.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final controller = context.watch<VaultController>();
    final settings = controller.settings;
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: PageFrame(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: 'Appearance',
              icon: Icons.palette_outlined,
              children: [
                ListTile(
                  title: const Text('Theme, accent, fonts, and sizes'),
                  subtitle: const Text('Live preview, applies everywhere'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AppearanceScreen(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Lock',
              icon: Icons.lock_outline,
              children: [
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
                        ? (PlatformGuard.supportsKeystoreBiometric
                              ? 'Unlocks with your fingerprint or face. The key stays in the Android Keystore'
                              : 'Stores a vault key in secure storage')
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
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Display',
              icon: Icons.visibility_outlined,
              children: [
                SwitchListTile(
                  title: const Text('Hide codes until tap'),
                  value: settings.hideCodes,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(hideCodes: value),
                  ),
                ),
                ListTile(
                  title: const Text('Sort'),
                  subtitle: Text(sortLabel(settings.sort)),
                  onTap: () => _pick<SortMode>(
                    context,
                    'Sort',
                    SortMode.values,
                    settings.sort,
                    sortLabel,
                    (value) => controller.updateSettings(
                      settings.copyWith(sort: value),
                    ),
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
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Clipboard',
              icon: Icons.content_paste_outlined,
              children: [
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
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Backup and import',
              icon: Icons.file_open_outlined,
              children: [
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
                ..._automaticBackupTiles(context, controller),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Sync',
              icon: Icons.sync,
              children: [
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
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Browser extension',
              icon: Icons.extension_outlined,
              children: [
                ListTile(
                  title: const Text('Browser bridge'),
                  subtitle: Text(
                    kIsWeb
                        ? 'Not available in the browser'
                        : controller.bridgeConfig.enabled
                        ? 'On. Paired browsers can ask for linked codes'
                        : 'Off. Let a paired browser ask for codes',
                  ),
                  onTap: kIsWeb
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (context) => const BridgeScreen(),
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Disguise',
              icon: Icons.theater_comedy_outlined,
              children: [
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
                    controller.hasDuress
                        ? 'Change duress PIN'
                        : 'Set duress PIN',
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
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: 'Security',
              icon: Icons.shield_outlined,
              children: [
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
                if (!kIsWeb && defaultTargetPlatform == TargetPlatform.linux)
                  const _SandboxTile(),
              ],
            ),
            const SizedBox(height: 14),
            const SectionCard(
              title: 'About',
              icon: Icons.info_outline,
              children: [
                ListTile(
                  title: Text(appName),
                  subtitle: Text(
                    'Version $appVersion. Apache License 2.0. Codes are generated on device.',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Material(
              color: palette.danger.withValues(alpha: 0.07),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: palette.danger.withValues(alpha: 0.35)),
              ),
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                title: Text(
                  'Erase vault',
                  style: TextStyle(color: palette.danger),
                ),
                subtitle: const Text(
                  'Deletes every account and shows setup again',
                ),
                onTap: () => _erase(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _automaticBackupTiles(
    BuildContext context,
    VaultController controller,
  ) {
    final backup = controller.backup;
    final sink = backup.sink;
    if (kIsWeb || sink == null || !sink.supported) {
      return [
        const ListTile(
          title: Text('Automatic backups'),
          subtitle: Text(
            'Automatic backups need a folder the app can write to. Use Export on this platform.',
          ),
        ),
      ];
    }
    return [
      ListenableBuilder(
        listenable: backup,
        builder: (context, _) {
          final config = backup.config;
          if (!controller.hasPassphrase && !config.enabled) {
            return Column(
              children: [
                const ListTile(
                  title: Text('Automatic backups'),
                  subtitle: Text(
                    'Backups copy the encrypted vault, so they are only readable with a passphrase. This vault has none.',
                  ),
                ),
                ListTile(
                  title: const Text('Set a PIN or password first'),
                  onTap: () => _changePassphrase(context),
                ),
              ],
            );
          }
          final result = backup.lastResult;
          final status = result == null
              ? 'No backup written yet'
              : result.ok
              ? 'Last backup ${result.fileName}, ${_sizeLabel(result.size)}'
              : backup.describeError();
          return Column(
            children: [
              SwitchListTile(
                title: const Text('Automatic backups'),
                subtitle: Text(
                  config.enabled && config.folderName.isNotEmpty
                      ? config.folderName
                      : 'Copies of the encrypted vault, protected by your passphrase',
                ),
                value: config.enabled,
                onChanged: (value) => _toggleBackup(context, controller, value),
              ),
              if (config.enabled) ...[
                ListTile(
                  title: const Text('Folder'),
                  subtitle: Text(
                    config.folderName.isEmpty
                        ? 'Not chosen'
                        : config.folderName,
                  ),
                  onTap: () => _pickBackupFolder(context, controller),
                ),
                ListTile(
                  title: const Text('Frequency'),
                  subtitle: Text(_frequencyLabel(config.frequency)),
                  onTap: () => _pick<BackupFrequency>(
                    context,
                    'Frequency',
                    BackupFrequency.values,
                    config.frequency,
                    _frequencyLabel,
                    (value) async {
                      await controller.backup.configure(
                        config.copyWith(frequency: value),
                      );
                    },
                  ),
                ),
                ListTile(
                  title: const Text('Backups to keep'),
                  subtitle: Text('${config.keepCount}'),
                  onTap: () => _pick<int>(
                    context,
                    'Backups to keep',
                    AutoBackupConfig.keepOptions,
                    config.keepCount,
                    (value) => '$value',
                    (value) async {
                      await controller.backup.configure(
                        config.copyWith(keepCount: value),
                      );
                    },
                  ),
                ),
                ListTile(
                  title: const Text('Back up now'),
                  onTap: () async {
                    final ok = await controller.backup.backupNow();
                    if (!context.mounted) return;
                    _toast(
                      context,
                      ok
                          ? 'Backup written and verified'
                          : controller.backup.describeError(),
                    );
                  },
                ),
                ListTile(
                  title: const Text('Last backup'),
                  subtitle: Text(status),
                  enabled: false,
                ),
              ],
            ],
          );
        },
      ),
    ];
  }

  String _sizeLabel(int size) {
    if (size < 1024) return '$size bytes';
    return '${(size / 1024).toStringAsFixed(1)} KB';
  }

  String _frequencyLabel(BackupFrequency frequency) {
    switch (frequency) {
      case BackupFrequency.onChange:
        return 'After every change';
      case BackupFrequency.daily:
        return 'Daily';
      case BackupFrequency.weekly:
        return 'Weekly';
    }
  }

  Future<void> _toggleBackup(
    BuildContext context,
    VaultController controller,
    bool value,
  ) async {
    final backup = controller.backup;
    if (!value) {
      await backup.configure(backup.config.copyWith(enabled: false));
      return;
    }
    if (!controller.hasPassphrase) {
      _toast(context, 'Set a PIN or password first');
      return;
    }
    if (backup.config.folder.isEmpty) {
      await _pickBackupFolder(context, controller);
      if (backup.config.folder.isEmpty) return;
    }
    await backup.configure(backup.config.copyWith(enabled: true));
    backup.start();
    if (!backup.config.enabled) return;
    await backup.backupNow();
  }

  Future<void> _pickBackupFolder(
    BuildContext context,
    VaultController controller,
  ) async {
    final backup = controller.backup;
    final sink = backup.sink;
    if (sink == null) return;
    try {
      final picked = await sink.pickFolder();
      if (picked == null) return;
      await backup.configure(
        backup.config.copyWith(
          folder: picked.ref,
          folderName: picked.displayName,
        ),
      );
    } on BackupException catch (error) {
      if (!context.mounted) return;
      if (error.detail == 'sandboxed-folder') {
        _toast(
          context,
          'Choose a folder under Documents, Downloads or Desktop because of the sandbox',
        );
      } else {
        _toast(context, 'That folder could not be used');
      }
    }
  }

  Future<void> _pick<T>(
    BuildContext context,
    String title,
    List<T> values,
    T current,
    String Function(T) label,
    Future<void> Function(T) onPick,
  ) async {
    final choice = await pickOption<T>(
      context: context,
      title: title,
      values: values,
      current: current,
      label: label,
    );
    if (choice != null) await onPick(choice);
  }

  Future<void> _changePassphrase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final factor = await pickOption<String>(
      context: context,
      title: 'Passphrase type',
      values: const ['pin', 'password'],
      current: controller.factor == 'password' ? 'password' : 'pin',
      label: (value) => value == 'pin' ? 'PIN' : 'Password',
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
    final choice = await pickOption<LauncherStyle>(
      context: context,
      title: 'Launcher icon',
      values: LauncherStyle.values,
      current: controller.settings.launcher,
      label: launcherLabel,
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
    final yes = await confirmDialog(
      context,
      title: 'Erase vault',
      body: 'This deletes every account on this device. Backups you already saved are not deleted. There is no undo.',
      confirm: 'Erase',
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

class _SandboxTile extends StatefulWidget {
  const _SandboxTile();

  @override
  State<_SandboxTile> createState() => _SandboxTileState();
}

class _SandboxTileState extends State<_SandboxTile> {
  SandboxStatus? _status;

  @override
  void initState() {
    super.initState();
    readSandboxStatus().then((status) {
      if (mounted) setState(() => _status = status);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = _status;
    return ListTile(
      title: const Text('Process sandbox'),
      subtitle: Text(status == null ? 'Checking' : status.describe()),
    );
  }
}
