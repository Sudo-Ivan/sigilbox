part of 'settings_screen.dart';

extension SettingsBackup on SettingsScreen {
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
}
