import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:sigilbox/models/account.dart';

enum SyncOutcome { applied, needsConfirm }

class SyncSnapshot {
  const SyncSnapshot({required this.accounts, required this.tombstones});

  final List<Account> accounts;
  final Map<String, int> tombstones;

  String get digest => syncDigest(accounts, tombstones);

  Map<String, Object?> toJson() => {
    'accounts': accounts.map((account) => account.toJson()).toList(),
    'tombstones': tombstones,
  };

  static SyncSnapshot fromJson(Object? raw) {
    if (raw is! Map) throw const FormatException('bad snapshot');
    final json = Map<String, Object?>.from(raw);
    final rawAccounts = json['accounts'];
    if (rawAccounts is! List || rawAccounts.length > 2000) {
      throw const FormatException('bad snapshot');
    }
    final accounts = <Account>[];
    for (final item in rawAccounts) {
      if (item is! Map) throw const FormatException('bad snapshot');
      accounts.add(Account.fromJson(Map<String, Object?>.from(item)));
    }
    final tombstones = <String, int>{};
    final rawTombstones = json['tombstones'];
    if (rawTombstones is Map) {
      for (final entry in rawTombstones.entries) {
        final value = entry.value;
        if (value is int && value >= 0) {
          tombstones[entry.key.toString()] = value;
        } else if (value is num && value.isFinite && value >= 0) {
          tombstones[entry.key.toString()] = value.toInt();
        }
      }
    }
    return SyncSnapshot(accounts: accounts, tombstones: tombstones);
  }
}

String syncDigest(List<Account> accounts, Map<String, int> tombstones) {
  final lines = <String>[];
  final ids = accounts.map((account) => account.id).toList()..sort();
  final byId = {for (final account in accounts) account.id: account};
  for (final id in ids) {
    lines.add('$id:${byId[id]!.modified}');
  }
  final gone = tombstones.keys.toList()..sort();
  for (final id in gone) {
    lines.add('x$id:${tombstones[id]}');
  }
  return sha256.convert(utf8.encode(lines.join('\n'))).toString();
}

class MergeReport {
  MergeReport({
    this.added = 0,
    this.updated = 0,
    this.removed = 0,
    this.kept = 0,
    this.suspiciousDeletes = 0,
    this.outcome = SyncOutcome.applied,
  });

  int added;
  int updated;
  int removed;
  int kept;
  int suspiciousDeletes;
  SyncOutcome outcome;
}

class MergeResult {
  const MergeResult(this.accounts, this.tombstones, this.report);
  final List<Account> accounts;
  final Map<String, int> tombstones;
  final MergeReport report;
}

String canonicalAccount(Account account) {
  final json = account.toJson()..remove('sort');
  return jsonEncode(json);
}

MergeResult mergeSnapshots(SyncSnapshot local, SyncSnapshot remote, int nowMs) {
  final clamp = nowMs + const Duration(hours: 24).inMilliseconds;
  final remoteAccounts = [
    for (final account in remote.accounts)
      account.modified > clamp ? account.copyWith(modified: nowMs) : account,
  ];
  final remoteTombstones = <String, int>{
    for (final entry in remote.tombstones.entries)
      entry.key: entry.value > clamp ? nowMs : entry.value,
  };
  final localById = {for (final account in local.accounts) account.id: account};
  final remoteById = {
    for (final account in remoteAccounts) account.id: account,
  };
  final tombstones = <String, int>{};
  for (final entry in local.tombstones.entries) {
    tombstones[entry.key] = entry.value;
  }
  for (final entry in remoteTombstones.entries) {
    final existing = tombstones[entry.key];
    if (existing == null || entry.value > existing) {
      tombstones[entry.key] = entry.value;
    }
  }
  final report = MergeReport();
  final merged = <Account>[];
  var appendSort = 0;
  for (final account in local.accounts) {
    if (account.sort >= appendSort) appendSort = account.sort + 1;
  }
  final ids = {...localById.keys, ...remoteById.keys};
  final extra = <Account>[];
  for (final id in ids) {
    final mine = localById[id];
    final theirs = remoteById[id];
    if (mine != null && theirs != null) {
      var winner = theirs.modified > mine.modified ? theirs : mine;
      if (theirs.modified == mine.modified) {
        winner = canonicalAccount(theirs).compareTo(canonicalAccount(mine)) < 0
            ? theirs
            : mine;
      }
      var result = winner;
      if (winner.kind == OtpKind.hotp) {
        final counter = mine.counter > theirs.counter
            ? mine.counter
            : theirs.counter;
        if (counter != winner.counter) {
          result = winner.copyWith(counter: counter);
        }
      }
      result = result.copyWith(sort: mine.sort);
      merged.add(result);
      if (canonicalAccount(result) == canonicalAccount(mine)) {
        report.kept++;
      } else {
        report.updated++;
      }
    } else if (mine != null) {
      final deletedAt = remoteTombstones[id];
      if (deletedAt != null && deletedAt >= mine.modified) {
        report.removed++;
      } else {
        merged.add(mine);
        report.kept++;
      }
    } else if (theirs != null) {
      final deletedAt = local.tombstones[id];
      if (deletedAt != null && deletedAt >= theirs.modified) {
        continue;
      }
      extra.add(theirs);
      report.added++;
    }
  }
  for (final account in extra) {
    merged.add(account.copyWith(sort: appendSort++));
  }
  merged.sort((a, b) => a.sort.compareTo(b.sort));
  final threshold = local.accounts.length * 30 ~/ 100;
  final limit = threshold > 5 ? threshold : 5;
  if (report.removed > limit) {
    report.outcome = SyncOutcome.needsConfirm;
    report.suspiciousDeletes = report.removed;
  }
  return MergeResult(merged, tombstones, report);
}
