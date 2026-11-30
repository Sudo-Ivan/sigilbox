import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sigilbox/app_info.dart';
import 'package:sigilbox/models/settings.dart';
import 'package:sigilbox/services/auto_backup.dart';
import 'package:sigilbox/services/backup_sink.dart';
import 'package:sigilbox/services/platform_guard.dart';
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

import 'package:sigilbox/ui/sandbox_tile.dart';

part 'settings_actions.dart';
part 'settings_backup.dart';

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
                  const SandboxTile(),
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
}
