import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:sigilbox/models/account.dart';
import 'package:sigilbox/sync/sync_merge.dart';

Account mkAccount(
  String id, {
  int modified = 1000,
  int sort = 0,
  int counter = 0,
  OtpKind kind = OtpKind.totp,
  String name = 'ivan',
}) {
  return normalizeDraft(
    id: id,
    issuer: 'GitHub',
    name: name,
    secret: 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ',
    kind: kind,
    algorithm: OtpAlgorithm.sha1,
    digits: 6,
    period: 30,
    counter: counter,
    group: '',
    sort: sort,
    note: '',
  ).copyWith(modified: modified);
}

SyncSnapshot snap(
  List<Account> accounts, [
  Map<String, int> tombstones = const {},
]) {
  return SyncSnapshot(accounts: accounts, tombstones: tombstones);
}

void main() {
  const now = 1000000;

  test('remote-only account is added and appended at the end', () {
    final local = snap([mkAccount('a', sort: 0)]);
    final remote = snap([mkAccount('a', sort: 0), mkAccount('b', sort: 1)]);
    final result = mergeSnapshots(local, remote, now);
    expect(result.report.added, 1);
    expect(result.accounts, hasLength(2));
    expect(result.accounts.last.id, 'b');
    expect(result.accounts.last.sort, 1);
    expect(result.accounts.first.sort, 0);
  });

  test('newer remote edit wins, older remote edit loses', () {
    final local = snap([mkAccount('a', modified: 2000, name: 'local')]);
    final newer = snap([mkAccount('a', modified: 3000, name: 'remote')]);
    final result = mergeSnapshots(local, newer, now);
    expect(result.report.updated, 1);
    expect(result.accounts.single.name, 'remote');
    expect(result.accounts.single.modified, 3000);

    final older = snap([mkAccount('a', modified: 1000, name: 'remote')]);
    final keep = mergeSnapshots(local, older, now);
    expect(keep.report.kept, 1);
    expect(keep.accounts.single.name, 'local');
  });

  test('tombstone removes the account only when newer than the edit', () {
    final local = snap([mkAccount('a', modified: 2000)]);
    final remoteGone = snap([], {'a': 3000});
    final removed = mergeSnapshots(local, remoteGone, now);
    expect(removed.report.removed, 1);
    expect(removed.accounts, isEmpty);
    expect(removed.tombstones['a'], 3000);

    final remoteStale = snap([], {'a': 1000});
    final kept = mergeSnapshots(local, remoteStale, now);
    expect(kept.report.removed, 0);
    expect(kept.accounts.single.id, 'a');
  });

  test('remote account is not added when a local tombstone is newer', () {
    final local = snap([], {'a': 3000});
    final remote = snap([mkAccount('a', modified: 2000)]);
    final result = mergeSnapshots(local, remote, now);
    expect(result.accounts, isEmpty);
    expect(result.report.added, 0);
    final newer = mergeSnapshots(
      local,
      snap([mkAccount('a', modified: 4000)]),
      now,
    );
    expect(newer.accounts.single.id, 'a');
    expect(newer.report.added, 1);
  });

  test('tie on modified converges to the same winner on both sides', () {
    final a = mkAccount('x', modified: 2000, name: 'alpha');
    final b = mkAccount('x', modified: 2000, name: 'beta');
    final ab = mergeSnapshots(snap([a]), snap([b]), now);
    final ba = mergeSnapshots(snap([b]), snap([a]), now);
    expect(ab.accounts.single.name, ba.accounts.single.name);
    expect(
      ab.accounts.single.name,
      canonicalAccount(a).compareTo(canonicalAccount(b)) < 0 ? 'alpha' : 'beta',
    );
  });

  test('hotp counter never decreases regardless of the winner', () {
    final local = snap([
      mkAccount('h', kind: OtpKind.hotp, counter: 9, modified: 1000),
    ]);
    final remote = snap([
      mkAccount('h', kind: OtpKind.hotp, counter: 4, modified: 2000),
    ]);
    final result = mergeSnapshots(local, remote, now);
    expect(result.accounts.single.counter, 9);
    final flip = mergeSnapshots(remote, local, now);
    expect(flip.accounts.single.counter, 9);
  });

  test('local sort is preserved for existing accounts', () {
    final local = snap([mkAccount('a', modified: 1000, sort: 7)]);
    final remote = snap([mkAccount('a', modified: 2000, sort: 3)]);
    final result = mergeSnapshots(local, remote, now);
    expect(result.accounts.single.sort, 7);
  });

  test('future timestamps are clamped on ingest', () {
    final future = now + const Duration(hours: 48).inMilliseconds;
    final remote = snap([mkAccount('a', modified: future)], {'z': future});
    final result = mergeSnapshots(snap([]), remote, now);
    expect(result.accounts.single.modified, now);
    expect(result.tombstones['z'], now);
    final skew = now + const Duration(hours: 1).inMilliseconds;
    final inside = mergeSnapshots(
      snap([]),
      snap([mkAccount('a', modified: skew)]),
      now,
    );
    expect(inside.accounts.single.modified, skew);
  });

  test('large deletion guard trips and reports suspicious deletes', () {
    final accounts = [
      for (var i = 0; i < 10; i++) mkAccount('a$i', modified: 1000, sort: i),
    ];
    final tombstones = {for (var i = 0; i < 10; i++) 'a$i': 2000};
    final result = mergeSnapshots(snap(accounts), snap([], tombstones), now);
    expect(result.report.outcome, SyncOutcome.needsConfirm);
    expect(result.report.suspiciousDeletes, 10);
  });

  test('small deletions do not trip the guard', () {
    final accounts = [
      for (var i = 0; i < 10; i++) mkAccount('a$i', modified: 1000, sort: i),
    ];
    final result = mergeSnapshots(
      snap(accounts),
      snap([], {'a0': 2000, 'a1': 2000, 'a2': 2000}),
      now,
    );
    expect(result.report.outcome, SyncOutcome.applied);
    expect(result.accounts, hasLength(7));
  });

  test('snapshot cap of 2000 accounts is enforced', () {
    final json = {
      'accounts': [for (var i = 0; i < 2001; i++) mkAccount('a$i').toJson()],
      'tombstones': <String, int>{},
    };
    expect(
      () => SyncSnapshot.fromJson(jsonDecode(jsonEncode(json))),
      throwsFormatException,
    );
    final ok = {
      'accounts': [mkAccount('a').toJson()],
      'tombstones': {'x': 5},
    };
    final parsed = SyncSnapshot.fromJson(jsonDecode(jsonEncode(ok)));
    expect(parsed.accounts.single.id, 'a');
    expect(parsed.tombstones['x'], 5);
  });

  test('digest is stable regardless of ordering', () {
    final one = snap(
      [mkAccount('b', modified: 2), mkAccount('a', modified: 1)],
      {'z': 3, 'y': 4},
    );
    final two = snap(
      [mkAccount('a', modified: 1), mkAccount('b', modified: 2)],
      {'y': 4, 'z': 3},
    );
    expect(one.digest, two.digest);
    final changed = snap(
      [mkAccount('a', modified: 9), mkAccount('b', modified: 2)],
      {'y': 4, 'z': 3},
    );
    expect(changed.digest, isNot(one.digest));
  });

  test('snapshot json round trips through the wire shape', () {
    final original = snap([mkAccount('a', modified: 1000)], {'x': 42});
    final parsed = SyncSnapshot.fromJson(
      jsonDecode(
        utf8.decode(
          Uint8List.fromList(utf8.encode(jsonEncode(original.toJson()))),
        ),
      ),
    );
    expect(parsed.accounts.single.id, 'a');
    expect(parsed.tombstones, {'x': 42});
    expect(parsed.digest, original.digest);
  });
}
