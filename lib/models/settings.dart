import 'package:sigilbox/l10n/l10n.dart';

enum ClipboardPolicy { off, s15, s30, s60, m2, m5 }

enum AutoLock { immediate, s30, m1, m5, m15, never }

enum LauncherStyle { sigil, calculator, calendar }

enum SortMode { issuer, name, manual }

class AppSettings {
  const AppSettings({
    required this.blockScreenshots,
    required this.clipboard,
    required this.hideCodes,
    required this.biometric,
    required this.autoLock,
    required this.launcher,
    required this.duressScreen,
    required this.duressWipe,
    required this.sort,
    required this.keepAwake,
    required this.confirmAlerts,
  });

  static const defaults = AppSettings(
    blockScreenshots: true,
    clipboard: ClipboardPolicy.s30,
    hideCodes: false,
    biometric: false,
    autoLock: AutoLock.m1,
    launcher: LauncherStyle.sigil,
    duressScreen: LauncherStyle.calculator,
    duressWipe: false,
    sort: SortMode.issuer,
    keepAwake: false,
    confirmAlerts: true,
  );

  final bool blockScreenshots;
  final ClipboardPolicy clipboard;
  final bool hideCodes;
  final bool biometric;
  final AutoLock autoLock;
  final LauncherStyle launcher;
  final LauncherStyle duressScreen;
  final bool duressWipe;
  final SortMode sort;
  final bool keepAwake;
  final bool confirmAlerts;

  Duration? get clipboardDuration => switch (clipboard) {
    ClipboardPolicy.off => null,
    ClipboardPolicy.s15 => const Duration(seconds: 15),
    ClipboardPolicy.s30 => const Duration(seconds: 30),
    ClipboardPolicy.s60 => const Duration(seconds: 60),
    ClipboardPolicy.m2 => const Duration(minutes: 2),
    ClipboardPolicy.m5 => const Duration(minutes: 5),
  };

  Duration? get autoLockDuration => switch (autoLock) {
    AutoLock.immediate => Duration.zero,
    AutoLock.s30 => const Duration(seconds: 30),
    AutoLock.m1 => const Duration(minutes: 1),
    AutoLock.m5 => const Duration(minutes: 5),
    AutoLock.m15 => const Duration(minutes: 15),
    AutoLock.never => null,
  };

  AppSettings copyWith({
    bool? blockScreenshots,
    ClipboardPolicy? clipboard,
    bool? hideCodes,
    bool? biometric,
    AutoLock? autoLock,
    LauncherStyle? launcher,
    LauncherStyle? duressScreen,
    bool? duressWipe,
    SortMode? sort,
    bool? keepAwake,
    bool? confirmAlerts,
  }) {
    return AppSettings(
      blockScreenshots: blockScreenshots ?? this.blockScreenshots,
      clipboard: clipboard ?? this.clipboard,
      hideCodes: hideCodes ?? this.hideCodes,
      biometric: biometric ?? this.biometric,
      autoLock: autoLock ?? this.autoLock,
      launcher: launcher ?? this.launcher,
      duressScreen: duressScreen ?? this.duressScreen,
      duressWipe: duressWipe ?? this.duressWipe,
      sort: sort ?? this.sort,
      keepAwake: keepAwake ?? this.keepAwake,
      confirmAlerts: confirmAlerts ?? this.confirmAlerts,
    );
  }
}

String clipboardLabel(AppLocalizations l10n, ClipboardPolicy value) =>
    switch (value) {
      ClipboardPolicy.off => l10n.off,
      ClipboardPolicy.s15 => l10n.durationSeconds(15),
      ClipboardPolicy.s30 => l10n.durationSeconds(30),
      ClipboardPolicy.s60 => l10n.durationMinutes(1),
      ClipboardPolicy.m2 => l10n.durationMinutes(2),
      ClipboardPolicy.m5 => l10n.durationMinutes(5),
    };

String autoLockLabel(AppLocalizations l10n, AutoLock value) => switch (value) {
  AutoLock.immediate => l10n.autoLockImmediately,
  AutoLock.s30 => l10n.durationSeconds(30),
  AutoLock.m1 => l10n.durationMinutes(1),
  AutoLock.m5 => l10n.durationMinutes(5),
  AutoLock.m15 => l10n.durationMinutes(15),
  AutoLock.never => l10n.autoLockNever,
};

String launcherLabel(AppLocalizations l10n, LauncherStyle value) =>
    switch (value) {
      LauncherStyle.sigil => l10n.appName,
      LauncherStyle.calculator => l10n.launcherCalculator,
      LauncherStyle.calendar => l10n.launcherCalendar,
    };

String sortLabel(AppLocalizations l10n, SortMode value) => switch (value) {
  SortMode.issuer => l10n.sortIssuer,
  SortMode.name => l10n.sortAccountName,
  SortMode.manual => l10n.sortManual,
};
