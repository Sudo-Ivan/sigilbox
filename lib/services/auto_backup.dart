import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sigilbox/crypto/vault_codec.dart';
import 'package:sigilbox/services/backup_sink.dart';

enum BackupFrequency { onChange, daily, weekly }

class AutoBackupConfig {
  const AutoBackupConfig({
    this.enabled = false,
    this.frequency = BackupFrequency.onChange,
    this.keepCount = 5,
    this.folder = '',
    this.folderName = '',
  });

  final bool enabled;
  final BackupFrequency frequency;
  final int keepCount;
  final String folder;
  final String folderName;

  static const keepOptions = [3, 5, 10, 30];

  AutoBackupConfig copyWith({
    bool? enabled,
    BackupFrequency? frequency,
    int? keepCount,
    String? folder,
    String? folderName,
  }) {
    return AutoBackupConfig(
      enabled: enabled ?? this.enabled,
      frequency: frequency ?? this.frequency,
      keepCount: keepCount ?? this.keepCount,
      folder: folder ?? this.folder,
      folderName: folderName ?? this.folderName,
    );
  }
}

class BackupResult {
  const BackupResult({
    required this.ok,
    required this.time,
    this.fileName = '',
    this.size = 0,
    this.error,
  });

  final bool ok;
  final DateTime time;
  final String fileName;
  final int size;
  final BackupErrorKind? error;
}

final backupNamePattern = RegExp(r'^sigilbox-\d{8}-\d{6}\.sgx$');

String backupFileName(DateTime utc) {
  String two(int v) => v.toString().padLeft(2, '0');
  return 'sigilbox-${utc.year}${two(utc.month)}${two(utc.day)}-'
      '${two(utc.hour)}${two(utc.minute)}${two(utc.second)}.sgx';
}

/// copies the encrypted vault container into a user-chosen folder. the copy
/// stays protected by the vault passphrase, so no extra secret is stored.
/// owned by VaultController; all file IO is fire-and-forget off the ui path.
class AutoBackup extends ChangeNotifier {
  AutoBackup({
    this.sink,
    this._prefs,
    this.readVaultBytes,
    DateTime Function()? clock,
    Duration? tick,
  }) : _clock = clock ?? DateTime.now,
       _tick = tick ?? const Duration(seconds: 30);

  final BackupSink? sink;
  SharedPreferences? _prefs;
  final Future<Uint8List?> Function()? readVaultBytes;
  final DateTime Function() _clock;
  final Duration _tick;

  AutoBackupConfig config = const AutoBackupConfig();
  BackupResult? lastResult;
  int consecutiveFailures = 0;

  Timer? _ticker;
  Timer? _debounce;
  bool _dirty = false;
  bool _running = false;
  bool _started = false;
  DateTime? _nextRetry;
  DateTime? _lastSuccess;

  static const _prefix = 'sigilbox.backup.';

  Future<void> load() async {
    final SharedPreferences prefs;
    try {
      prefs = _prefs ?? await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    _prefs = prefs;
    final enabled = prefs.getBool('${_prefix}enabled') ?? false;
    final freqName = prefs.getString('${_prefix}frequency') ?? 'onChange';
    config = AutoBackupConfig(
      enabled: enabled,
      frequency:
          BackupFrequency.values.asNameMap()[freqName] ??
          BackupFrequency.onChange,
      keepCount: prefs.getInt('${_prefix}keep') ?? 5,
      folder: prefs.getString('${_prefix}folder') ?? '',
      folderName: prefs.getString('${_prefix}folderName') ?? '',
    );
    final lastTime = prefs.getInt('${_prefix}lastTime') ?? 0;
    if (lastTime > 0) {
      lastResult = BackupResult(
        ok: prefs.getBool('${_prefix}lastOk') ?? false,
        time: DateTime.fromMillisecondsSinceEpoch(lastTime),
        fileName: prefs.getString('${_prefix}lastFile') ?? '',
        size: prefs.getInt('${_prefix}lastSize') ?? 0,
        error: _errorFromName(prefs.getString('${_prefix}lastError')),
      );
      if (lastResult!.ok) _lastSuccess = lastResult!.time;
    }
    consecutiveFailures = prefs.getInt('${_prefix}failures') ?? 0;
  }

  BackupErrorKind? _errorFromName(String? name) {
    if (name == null) return null;
    for (final kind in BackupErrorKind.values) {
      if (kind.name == name) return kind;
    }
    return null;
  }

  Future<void> save() async {
    final SharedPreferences prefs;
    try {
      prefs = _prefs ?? await SharedPreferences.getInstance();
    } catch (_) {
      return;
    }
    _prefs = prefs;
    await prefs.setBool('${_prefix}enabled', config.enabled);
    await prefs.setString('${_prefix}frequency', config.frequency.name);
    await prefs.setInt('${_prefix}keep', config.keepCount);
    await prefs.setString('${_prefix}folder', config.folder);
    await prefs.setString('${_prefix}folderName', config.folderName);
    await prefs.setInt('${_prefix}failures', consecutiveFailures);
    final result = lastResult;
    if (result != null) {
      await prefs.setInt(
        '${_prefix}lastTime',
        result.time.millisecondsSinceEpoch,
      );
      await prefs.setBool('${_prefix}lastOk', result.ok);
      await prefs.setString('${_prefix}lastFile', result.fileName);
      await prefs.setInt('${_prefix}lastSize', result.size);
      await prefs.setString('${_prefix}lastError', result.error?.name ?? '');
    }
  }

  Future<void> configure(AutoBackupConfig next) async {
    config = next;
    await save();
    if (!next.enabled) {
      stop();
    } else if (_started) {
      _ensureTicker();
    }
    notifyListeners();
  }

  void start() {
    _started = true;
    _ensureTicker();
  }

  void _ensureTicker() {
    if (!config.enabled) return;
    _ticker ??= Timer.periodic(_tick, (_) => unawaited(_tickNow()));
  }

  void stop() {
    _started = false;
    _ticker?.cancel();
    _ticker = null;
    _debounce?.cancel();
    _debounce = null;
  }

  /// a vault change was persisted. backs up after a quiet minute so a burst
  /// of edits produces a single copy.
  void noteChanged() {
    if (!config.enabled || config.folder.isEmpty) return;
    _dirty = true;
    if (config.frequency != BackupFrequency.onChange || !_started) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 60), () => unawaited(_tickNow()));
  }

  /// lock-time backup for changes not yet copied out.
  Future<void> onLock() async {
    if (!config.enabled || !_dirty) return;
    await backupNow();
  }

  bool get _dueBySchedule {
    if (config.frequency == BackupFrequency.onChange) return _dirty;
    final last = _lastSuccess;
    if (last == null) return true;
    final gap = config.frequency == BackupFrequency.daily
        ? const Duration(days: 1)
        : const Duration(days: 7);
    return _clock().difference(last) >= gap && _dirty;
  }

  Future<void> _tickNow() async {
    if (!_started || !config.enabled || config.folder.isEmpty) return;
    if (!_dueBySchedule) return;
    final retry = _nextRetry;
    if (retry != null && _clock().isBefore(retry)) return;
    await backupNow();
  }

  Future<bool> backupNow() async {
    if (_running) return false;
    if (!config.enabled || config.folder.isEmpty) return false;
    _running = true;
    try {
      return await _run();
    } finally {
      _running = false;
    }
  }

  Future<bool> _run() async {
    final sink = this.sink;
    final reader = readVaultBytes;
    if (sink == null || reader == null) return false;
    final now = _clock();
    try {
      final bytes = await reader();
      if (bytes == null || bytes.isEmpty) {
        throw const BackupException(BackupErrorKind.writeFailed);
      }
      await sink.check(config.folder);
      final name = backupFileName(now.toUtc());
      await sink.write(config.folder, name, bytes);
      final entries = await sink.list(config.folder);
      final written = entries.firstWhere(
        (entry) => entry.name == name,
        orElse: () => throw const BackupException(BackupErrorKind.verifyFailed),
      );
      final readBack = await sink.read(config.folder, written);
      if (!_sameBytes(readBack, bytes)) {
        throw const BackupException(BackupErrorKind.verifyFailed);
      }
      try {
        unpackVault(readBack);
      } catch (_) {
        throw const BackupException(BackupErrorKind.verifyFailed);
      }
      await _retain(sink, entries);
      _dirty = false;
      consecutiveFailures = 0;
      _nextRetry = null;
      _lastSuccess = now;
      lastResult = BackupResult(
        ok: true,
        time: now,
        fileName: name,
        size: bytes.length,
      );
      await save();
      notifyListeners();
      return true;
    } on BackupException catch (error) {
      await _failed(now, error.kind);
      return false;
    } catch (_) {
      await _failed(now, BackupErrorKind.writeFailed);
      return false;
    }
  }

  Future<void> _retain(BackupSink sink, List<BackupEntry> entries) async {
    final ours =
        entries
            .where((entry) => backupNamePattern.hasMatch(entry.name))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    while (ours.length > config.keepCount) {
      final oldest = ours.removeAt(0);
      await sink.delete(config.folder, oldest);
    }
  }

  Future<void> _failed(DateTime now, BackupErrorKind kind) async {
    consecutiveFailures += 1;
    final minutes = 1 << (consecutiveFailures - 1).clamp(0, 6);
    _nextRetry = now.add(Duration(minutes: minutes));
    lastResult = BackupResult(ok: false, time: now, error: kind);
    await save();
    notifyListeners();
  }

  bool _sameBytes(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  String describeError() {
    switch (lastResult?.error) {
      case BackupErrorKind.folderMissing:
        return 'The backup folder is missing';
      case BackupErrorKind.permissionLost:
        return 'The app lost permission to write in the backup folder';
      case BackupErrorKind.verifyFailed:
        return 'The backup could not be verified after writing';
      case BackupErrorKind.writeFailed:
        return 'The backup could not be written';
      case null:
        return '';
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
