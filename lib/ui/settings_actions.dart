part of 'settings_screen.dart';

extension SettingsActions on SettingsScreen {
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
      title: factor == 'pin'
          ? context.l10n.setNewPin
          : context.l10n.newPassword,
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
      body: context.l10n.setRemovePassphraseBody,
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
        body: context.l10n.setRemoveHardwareBody,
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
      body: context.l10n.setRemoveDuressBody,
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
