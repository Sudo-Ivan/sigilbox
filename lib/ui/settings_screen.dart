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
import 'package:sigilbox/l10n/l10n.dart';
import 'package:sigilbox/l10n/ui_message.dart';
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
      appBar: AppBar(title: Text(context.l10n.settingsTitle)),
      body: PageFrame(
        maxWidth: 720,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: context.l10n.appearanceTile,
              icon: Icons.palette_outlined,
              children: [
                ListTile(
                  title: Text(context.l10n.appearanceSubtitle),
                  subtitle: Text(context.l10n.livePreviewNote),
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
              title: context.l10n.lock,
              icon: Icons.lock_outline,
              children: [
                ListTile(
                  title: Text(context.l10n.changePassphrase),
                  subtitle: Text(
                    controller.factor == 'none'
                        ? context.l10n.noneSet
                        : controller.factor == 'pin'
                        ? 'PIN'
                        : context.l10n.password,
                  ),
                  onTap: () => _changePassphrase(context),
                ),
                if (!controller.webNeedsPassphrase && controller.hasPassphrase)
                  ListTile(
                    title: Text(context.l10n.removePassphrase),
                    onTap: () => _removePassphrase(context),
                  ),
                SwitchListTile(
                  title: Text(context.l10n.biometricUnlock),
                  subtitle: Text(
                    controller.hasHardware
                        ? context.l10n.biometricHardwareConflict
                        : controller.biometricAvailable
                        ? (PlatformGuard.supportsKeystoreBiometric
                              ? context.l10n.biometricSubtitle
                              : context.l10n.biometricStoreKey)
                        : context.l10n.noBiometrics,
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
                  title: Text(context.l10n.autoLockTile),
                  subtitle: Text(
                    autoLockLabel(context.l10n, settings.autoLock),
                  ),
                  onTap: () => _pick<AutoLock>(
                    context,
                    context.l10n.autoLockTile,
                    AutoLock.values,
                    settings.autoLock,
                    (v) => autoLockLabel(context.l10n, v),
                    (value) => controller.updateSettings(
                      settings.copyWith(autoLock: value),
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    controller.hasHardware
                        ? context.l10n.hardwareKeyReplace
                        : context.l10n.hardwareKeyEnroll,
                  ),
                  subtitle: Text(
                    PlatformGuard.supportsHardwareKey
                        ? context.l10n.hardwareKeySubtitle
                        : context.l10n.hardwareKeyTransport,
                  ),
                  onTap: PlatformGuard.supportsHardwareKey
                      ? () => _hardware(context, enroll: true)
                      : null,
                ),
                if (controller.hasHardware)
                  ListTile(
                    title: Text(context.l10n.hardwareKeyRemove),
                    onTap: () => _hardware(context, enroll: false),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: context.l10n.secDisplay,
              icon: Icons.visibility_outlined,
              children: [
                SwitchListTile(
                  title: Text(context.l10n.hideCodesTile),
                  value: settings.hideCodes,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(hideCodes: value),
                  ),
                ),
                ListTile(
                  title: Text(context.l10n.sortTile),
                  subtitle: Text(sortLabel(context.l10n, settings.sort)),
                  onTap: () => _pick<SortMode>(
                    context,
                    context.l10n.sortTile,
                    SortMode.values,
                    settings.sort,
                    (v) => sortLabel(context.l10n, v),
                    (value) => controller.updateSettings(
                      settings.copyWith(sort: value),
                    ),
                  ),
                ),
                SwitchListTile(
                  title: Text(context.l10n.keepAwakeTile),
                  subtitle: Text(context.l10n.whileAppOpen),
                  value: settings.keepAwake,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(keepAwake: value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: context.l10n.clipboardSection,
              icon: Icons.content_paste_outlined,
              children: [
                ListTile(
                  title: Text(context.l10n.clipboardTile),
                  subtitle: Text(
                    clipboardLabel(context.l10n, settings.clipboard),
                  ),
                  onTap: () => _pick<ClipboardPolicy>(
                    context,
                    context.l10n.clipboardTile,
                    ClipboardPolicy.values,
                    settings.clipboard,
                    (v) => clipboardLabel(context.l10n, v),
                    (value) => controller.updateSettings(
                      settings.copyWith(clipboard: value),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: context.l10n.secBackup,
              icon: Icons.file_open_outlined,
              children: [
                ListTile(
                  title: Text(context.l10n.exportEncrypted),
                  onTap: () => _exportBackup(context),
                ),
                ListTile(
                  title: Text(context.l10n.exportSeed),
                  subtitle: Text(context.l10n.notEncryptedConfirm),
                  onTap: () => _exportSeeds(context),
                ),
                ListTile(
                  title: Text(context.l10n.import),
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
              title: context.l10n.sync,
              icon: Icons.sync,
              children: [
                ListTile(
                  title: Text(context.l10n.sync),
                  subtitle: Text(
                    kIsWeb
                        ? context.l10n.notAvailableBrowser
                        : !controller.syncConfig.enabled
                        ? context.l10n.syncOff
                        : (controller.syncServiceOrNull?.pending != null
                              ? context.l10n.needsAttention
                              : context.l10n.syncOn),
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
              title: context.l10n.secBrowser,
              icon: Icons.extension_outlined,
              children: [
                ListTile(
                  title: Text(context.l10n.bridgeTile),
                  subtitle: Text(
                    kIsWeb
                        ? context.l10n.notAvailableBrowser
                        : controller.bridgeConfig.enabled
                        ? context.l10n.bridgeOn
                        : context.l10n.bridgeOff,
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
              title: context.l10n.disguiseTile,
              icon: Icons.theater_comedy_outlined,
              children: [
                ListTile(
                  title: Text(context.l10n.launcherIcon),
                  subtitle: Text(
                    context.l10n.launcherAppliedNote(
                      launcherLabel(context.l10n, settings.launcher),
                    ),
                  ),
                  onTap: () => _launcher(context),
                ),
                ListTile(
                  title: Text(context.l10n.duressScreen),
                  subtitle: Text(
                    launcherLabel(context.l10n, settings.duressScreen),
                  ),
                  onTap: () => _pick<LauncherStyle>(
                    context,
                    context.l10n.duressScreen,
                    const [LauncherStyle.calculator, LauncherStyle.calendar],
                    settings.duressScreen,
                    (v) => launcherLabel(context.l10n, v),
                    (value) => controller.updateSettings(
                      settings.copyWith(duressScreen: value),
                    ),
                  ),
                ),
                ListTile(
                  title: Text(
                    controller.hasDuress
                        ? context.l10n.duressPinChange
                        : context.l10n.duressPinSet,
                  ),
                  subtitle: Text(context.l10n.disguiseSubtitle),
                  onTap: () => _duress(context),
                ),
                if (controller.hasDuress)
                  SwitchListTile(
                    title: Text(context.l10n.duressPinWipes),
                    subtitle: Text(context.l10n.duressKeepDisguise),
                    value: settings.duressWipe,
                    onChanged: (value) => _wipeToggle(context, value),
                  ),
                if (controller.hasDuress)
                  ListTile(
                    title: Text(context.l10n.duressPinRemove),
                    onTap: () => _removeDuress(context),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            SectionCard(
              title: context.l10n.secSecurity,
              icon: Icons.shield_outlined,
              children: [
                SwitchListTile(
                  title: Text(context.l10n.blockScreenshots),
                  subtitle: Text(
                    PlatformGuard.supportsSecureFlag
                        ? context.l10n.blockScreenshotsAndroid
                        : context.l10n.blockScreenshotsOther,
                  ),
                  value: settings.blockScreenshots,
                  onChanged: (value) => controller.updateSettings(
                    settings.copyWith(blockScreenshots: value),
                  ),
                ),
                SwitchListTile(
                  title: Text(context.l10n.steamAlerts),
                  subtitle: Text(context.l10n.steamAlertsSubtitle),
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
            SectionCard(
              title: context.l10n.secAbout,
              icon: Icons.info_outline,
              children: [
                ListTile(
                  title: Text(appName),
                  subtitle: Text(context.l10n.aboutVersion(appVersion)),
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
                  context.l10n.eraseVault,
                  style: TextStyle(color: palette.danger),
                ),
                subtitle: Text(context.l10n.eraseVaultSubtitle),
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
        ListTile(
          title: Text(context.l10n.autoBackups),
          subtitle: Text(context.l10n.backupNeedFolder),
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
                ListTile(
                  title: Text(context.l10n.autoBackups),
                  subtitle: Text(context.l10n.backupNoPassphraseNote),
                ),
                ListTile(
                  title: Text(context.l10n.needsPinFirst),
                  onTap: () => _changePassphrase(context),
                ),
              ],
            );
          }
          final result = backup.lastResult;
          final status = result == null
              ? context.l10n.noBackupYet
              : result.ok
              ? context.l10n.lastBackupNamed(
                  result.fileName,
                  _sizeLabel(context.l10n, result.size),
                )
              : backup.describeError(context.l10n);
          return Column(
            children: [
              SwitchListTile(
                title: Text(context.l10n.autoBackups),
                subtitle: Text(
                  config.enabled && config.folderName.isNotEmpty
                      ? config.folderName
                      : context.l10n.backupCopyNote,
                ),
                value: config.enabled,
                onChanged: (value) => _toggleBackup(context, controller, value),
              ),
              if (config.enabled) ...[
                ListTile(
                  title: Text(context.l10n.folderTile),
                  subtitle: Text(
                    config.folderName.isEmpty
                        ? context.l10n.notChosen
                        : config.folderName,
                  ),
                  onTap: () => _pickBackupFolder(context, controller),
                ),
                ListTile(
                  title: Text(context.l10n.frequencyTile),
                  subtitle: Text(
                    _frequencyLabel(context.l10n, config.frequency),
                  ),
                  onTap: () => _pick<BackupFrequency>(
                    context,
                    context.l10n.frequencyTile,
                    BackupFrequency.values,
                    config.frequency,
                    (v) => _frequencyLabel(context.l10n, v),
                    (value) async {
                      await controller.backup.configure(
                        config.copyWith(frequency: value),
                      );
                    },
                  ),
                ),
                ListTile(
                  title: Text(context.l10n.backupsToKeep),
                  subtitle: Text('${config.keepCount}'),
                  onTap: () => _pick<int>(
                    context,
                    context.l10n.backupsToKeep,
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
                  title: Text(context.l10n.backupNow),
                  onTap: () async {
                    final ok = await controller.backup.backupNow();
                    if (!context.mounted) return;
                    _toast(
                      context,
                      ok
                          ? context.l10n.backupVerified
                          : controller.backup.describeError(context.l10n),
                    );
                  },
                ),
                ListTile(
                  title: Text(context.l10n.lastBackup),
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

  String _sizeLabel(AppLocalizations l10n, int size) {
    if (size < 1024) return l10n.sizeBytes(size);
    return l10n.sizeKilobytes((size / 1024).toStringAsFixed(1));
  }

  String _frequencyLabel(AppLocalizations l10n, BackupFrequency frequency) {
    switch (frequency) {
      case BackupFrequency.onChange:
        return l10n.freqAfterChange;
      case BackupFrequency.daily:
        return l10n.freqDaily;
      case BackupFrequency.weekly:
        return l10n.freqWeekly;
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
      _toast(context, context.l10n.needsPinFirst);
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
        _toast(context, context.l10n.backupFolderHint);
      } else {
        _toast(context, context.l10n.folderBad);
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
      title: context.l10n.passphraseType,
      values: const ['pin', 'password'],
      current: controller.factor == 'password' ? 'password' : 'pin',
      label: (value) => value == 'pin' ? 'PIN' : context.l10n.password,
    );
    if (factor == null || !context.mounted) return;
    String? current;
    if (controller.hasPassphrase) {
      current = await promptText(
        context: context,
        title: context.l10n.currentPassphrase,
        label: context.l10n.current,
      );
      if (current == null || !context.mounted) return;
    }
    final next = await promptText(
      context: context,
      title: factor == 'pin' ? 'New PIN' : context.l10n.newPassword,
      label: factor == 'pin' ? 'PIN' : context.l10n.password,
      minLength: factor == 'pin' ? 6 : 8,
      note: factor == 'pin' ? context.l10n.pinWeakWarning : null,
    );
    if (next == null || !context.mounted) return;
    final again = await promptText(
      context: context,
      title: context.l10n.confirm,
      label: context.l10n.repeat,
      minLength: factor == 'pin' ? 6 : 8,
    );
    if (again == null || !context.mounted) return;
    if (next != again) {
      _toast(context, context.l10n.entriesMismatch);
      return;
    }
    final error = await controller.changePassphrase(current, next, factor);
    if (!context.mounted) return;
    _toast(
      context,
      error?.resolve(context.l10n) ?? context.l10n.passphraseUpdated,
    );
  }

  Future<void> _removePassphrase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final sure = await confirmDialog(
      context,
      title: context.l10n.removePassphrase,
      body: 'The vault will no longer need a passphrase on this device. Anyone who can open the app storage may be able to open the vault.',
      confirm: context.l10n.removePassphrase,
    );
    if (sure != true || !context.mounted) return;
    final current = await promptText(
      context: context,
      title: context.l10n.currentPassphrase,
      label: context.l10n.current,
    );
    if (current == null || !context.mounted) return;
    final error = await controller.removePassphrase(current);
    if (!context.mounted) return;
    _toast(
      context,
      error?.resolve(context.l10n) ?? context.l10n.passphraseRemoved,
    );
  }

  Future<void> _launcher(BuildContext context) async {
    final controller = context.read<VaultController>();
    final choice = await pickOption<LauncherStyle>(
      context: context,
      title: context.l10n.launcherIcon,
      values: LauncherStyle.values,
      current: controller.settings.launcher,
      label: (v) => launcherLabel(context.l10n, v),
    );
    if (choice == null || !context.mounted) return;
    final error = await controller.setLauncher(choice);
    if (error != null && context.mounted) {
      _toast(context, error.resolve(context.l10n));
    }
  }

  Future<void> _hardware(BuildContext context, {required bool enroll}) async {
    final controller = context.read<VaultController>();
    if (!enroll) {
      final sure = await confirmDialog(
        context,
        title: context.l10n.hardwareKeyRemove,
        body: 'The hardware key will no longer protect this vault. Only the passphrase will be needed.',
        confirm: context.l10n.hardwareKeyRemove,
      );
      if (sure != true || !context.mounted) return;
    }
    final passphrase = await promptText(
      context: context,
      title: enroll
          ? context.l10n.enrollHardwareKeyTitle
          : context.l10n.hardwareKeyRemove,
      label: context.l10n.vaultPassphrase,
    );
    if (passphrase == null || !context.mounted) return;
    final error = enroll
        ? await controller.enrollHardware(passphrase)
        : await controller.clearHardware(passphrase);
    if (!context.mounted) return;
    _toast(
      context,
      error?.resolve(context.l10n) ??
          (enroll
              ? context.l10n.hardwareKeyEnrolled
              : context.l10n.hardwareKeyRemoved),
    );
  }

  Future<void> _duress(BuildContext context) async {
    final controller = context.read<VaultController>();
    final pin = await promptText(
      context: context,
      title: context.l10n.duressPin,
      label: context.l10n.pinDigits,
      minLength: 4,
    );
    if (pin == null || !context.mounted) return;
    final error = await controller.enableDuress(pin);
    if (!context.mounted) return;
    _toast(
      context,
      error?.resolve(context.l10n) ?? context.l10n.duressPinSaved,
    );
  }

  Future<void> _removeDuress(BuildContext context) async {
    final controller = context.read<VaultController>();
    final sure = await confirmDialog(
      context,
      title: context.l10n.duressPinRemove,
      body: 'The duress PIN will stop working. This does not delete the vault.',
      confirm: context.l10n.duressPinRemove,
    );
    if (sure == true) await controller.clearDuress();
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
      title: context.l10n.confirmWipeTitle,
      label: context.l10n.typeWipe,
      obscure: false,
      minLength: 4,
    );
    if (!context.mounted) return;
    if (typed != 'WIPE') {
      _toast(context, context.l10n.wipeNotEnabled);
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
      title: context.l10n.backupPassword,
      label: context.l10n.atLeast8,
      minLength: 8,
    );
    if (password == null || !context.mounted) return;
    final again = await promptText(
      context: context,
      title: context.l10n.backupPassword,
      label: context.l10n.repeat,
      minLength: 8,
    );
    if (again == null || !context.mounted) return;
    if (password != again) {
      _toast(context, context.l10n.passwordsMismatch);
      return;
    }
    final bytes = await controller.buildBackup(password);
    if (!context.mounted) return;
    final saved = await controller.saveFile('sigilbox-backup.sigilbox', bytes);
    if (!context.mounted) return;
    _toast(
      context,
      saved ? context.l10n.backupSaved : context.l10n.exportCancelled,
    );
  }

  Future<void> _exportSeeds(BuildContext context) async {
    final controller = context.read<VaultController>();
    final confirm = await promptText(
      context: context,
      title: context.l10n.confirmExportTitle,
      label: controller.hasPassphrase
          ? context.l10n.vaultPassphrase
          : context.l10n.typeExport,
      obscure: controller.hasPassphrase,
      minLength: controller.hasPassphrase ? 1 : 6,
    );
    if (confirm == null || !context.mounted) return;
    final ok = await controller.confirmPassphrase(confirm);
    if (!context.mounted) return;
    if (!ok) {
      _toast(context, context.l10n.confirmMismatch);
      return;
    }
    final saved = await controller.saveFile(
      'sigilbox-seeds.json',
      controller.buildSeeds(),
    );
    if (!context.mounted) return;
    _toast(
      context,
      saved ? context.l10n.seedSavedNote : context.l10n.exportCancelled,
    );
  }

  Future<void> _erase(BuildContext context) async {
    final controller = context.read<VaultController>();
    final yes = await confirmDialog(
      context,
      title: context.l10n.eraseVault,
      body: context.l10n.eraseConfirmBody,
      confirm: context.l10n.erase,
    );
    if (yes != true || !context.mounted) return;
    final typed = await promptText(
      context: context,
      title: context.l10n.confirmEraseTitle,
      label: controller.hasPassphrase
          ? context.l10n.vaultPassphrase
          : context.l10n.typeErase,
      obscure: controller.hasPassphrase,
      minLength: controller.hasPassphrase ? 1 : 5,
    );
    if (typed == null || !context.mounted) return;
    final error = await controller.eraseVault(typed);
    if (!context.mounted) return;
    if (error != null) {
      _toast(context, error.resolve(context.l10n));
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
      title: Text(context.l10n.processSandbox),
      subtitle: Text(
        status == null ? context.l10n.checking : status.describe(),
      ),
    );
  }
}
