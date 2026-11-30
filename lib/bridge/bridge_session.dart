part of 'bridge_service.dart';

class _BridgeSession {
  _BridgeSession({
    required this.service,
    required this.channel,
    required this.isPairing,
  });

  final BridgeService service;
  final SyncChannel channel;
  final bool isPairing;
  PairedBrowser? browser;
  String browserName = '';
  bool _closed = false;

  Future<void> close() async {
    if (_closed) return;
    _closed = true;
    await channel.close();
  }

  Future<void> send(Object? json) async {
    await channel.send(Uint8List.fromList(utf8.encode(jsonEncode(json))));
  }

  Future<void> run() async {
    try {
      await for (final frame in channel.messages) {
        if (frame.length > maxBridgeMessage) {
          await close();
          return;
        }
        final Object? decoded;
        try {
          decoded = jsonDecode(utf8.decode(frame));
        } catch (_) {
          await close();
          return;
        }
        if (decoded is! Map) continue;
        final type = decoded['t']?.toString() ?? '';
        if (type == 'ping') {
          unawaited(send({'t': 'pong'}));
          continue;
        }
        final keepGoing = await _handle(type, decoded);
        if (!keepGoing) return;
      }
    } catch (_) {}
    await close();
  }

  Future<bool> _handle(String type, Map decoded) async {
    final service = this.service;
    final host = service.host;
    if (type == 'hello') {
      final browserType = decoded['browser']?.toString() ?? '';
      final name = (decoded['name']?.toString() ?? '').trim();
      browserName = name.length > 60 ? name.substring(0, 60) : name;
      if (isPairing) {
        await service._finishPairing(
          this,
          browserType,
          browserName.isEmpty ? 'Browser' : browserName,
        );
        if (browser == null) return false;
      } else {
        browser = _matchBrowser();
        if (browser == null) {
          await close();
          return false;
        }
        if (browser!.name.isNotEmpty) browserName = browser!.name;
      }
      final current = browser!;
      await send({
        't': 'hello',
        'ver': 1,
        'state': host.isUnlocked ? 'unlocked' : 'locked',
        'comfort': current.comfort.name,
      });
      return true;
    }
    final current = browser ?? _matchBrowser();
    if (current == null) {
      await close();
      return false;
    }
    browser = current;
    if (type == 'find') {
      await _handleFind(decoded);
      return true;
    }
    if (type == 'code') {
      await _handleCode(decoded, current);
      return true;
    }
    if (type == 'link') {
      await _handleLink(decoded, current);
      return true;
    }
    return true;
  }

  PairedBrowser? _matchBrowser() {
    for (final candidate in service.host.bridgeConfig.browsers) {
      try {
        if (constantTimeEquals(
          Uint8List.fromList(base64Decode(candidate.pub)),
          channel.peerPub,
        )) {
          return candidate;
        }
      } catch (_) {}
    }
    return null;
  }

  List<Account> _linkedAccounts(String host) {
    return [
      for (final account in service.host.accountsForBridge())
        if (account.domains.any((d) => hostMatches(d, host))) account,
    ];
  }

  Future<void> _handleFind(Map decoded) async {
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    if (origin == null) {
      await send({'t': 'candidates', 'items': const [], 'canLink': false});
      return;
    }
    final linked = _linkedAccounts(origin.host);
    await send({
      't': 'candidates',
      'items': [
        for (final account in linked)
          {
            'id': account.id,
            'issuer': account.issuer,
            'name': account.name,
            'linked': true,
          },
      ],
      if (linked.isEmpty) 'canLink': true,
    });
    service.addAudit(
      browserName,
      origin.host,
      linked.isEmpty ? 'find empty' : 'find ${linked.length}',
    );
  }

  Future<void> _handleCode(Map decoded, PairedBrowser current) async {
    final service = this.service;
    final host = service.host;
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    final id = decoded['id']?.toString() ?? '';
    Future<void> deny(BridgeDenyReason reason, String hostName) async {
      await send({'t': 'denied', 'reason': reason.wire});
      service.addAudit(browserName, hostName, 'denied.${reason.wire}');
    }

    final hostName = origin?.host ?? '';
    if (origin == null || id.isEmpty) {
      await deny(BridgeDenyReason.unsupported, hostName);
      return;
    }
    final account = host.bridgeAccount(id);
    if (account == null) {
      await deny(BridgeDenyReason.unlinked, hostName);
      return;
    }
    final linked = account.domains.any((d) => hostMatches(d, origin.host));
    final rateLimited = !service._rateLimiter.allow(current.id);
    final decision = decide(
      BridgeRequest(
        host: origin.host,
        scheme: origin.scheme,
        linked: linked,
        isHotp: account.kind == OtpKind.hotp,
      ),
      BridgeState(
        comfort: current.comfort,
        vaultUnlocked: host.isUnlocked,
        appActive: host.appActive,
        rateLimited: rateLimited,
      ),
    );
    if (decision.verdict == BridgeVerdict.deny) {
      await deny(decision.reason ?? BridgeDenyReason.unsupported, hostName);
      return;
    }
    var approved = true;
    if (decision.verdict == BridgeVerdict.prompt) {
      final choice = await service.raisePrompt(
        kind: BridgePromptKind.code,
        browserName: browserName,
        host: origin.host,
        accountId: account.id,
        accountLabel: account.label,
        candidates: const [],
      );
      approved = choice != null;
    }
    if (!approved) {
      await deny(BridgeDenyReason.declined, hostName);
      return;
    }
    final fresh = host.bridgeAccount(id);
    if (fresh == null) {
      await deny(BridgeDenyReason.unlinked, hostName);
      return;
    }
    final freshDecision = decide(
      BridgeRequest(
        host: origin.host,
        scheme: origin.scheme,
        linked: fresh.domains.any((d) => hostMatches(d, origin.host)),
        isHotp: fresh.kind == OtpKind.hotp,
      ),
      BridgeState(
        comfort: current.comfort,
        vaultUnlocked: host.isUnlocked,
        appActive: host.appActive,
        rateLimited: false,
      ),
    );
    if (freshDecision.verdict == BridgeVerdict.deny) {
      await deny(
        freshDecision.reason ?? BridgeDenyReason.unsupported,
        hostName,
      );
      return;
    }
    final code = host.bridgeCodeFor(id);
    if (code == null) {
      await deny(BridgeDenyReason.unsupported, hostName);
      return;
    }
    await send({
      't': 'code',
      'code': code,
      'validFor': host.bridgeValidFor(id),
    });
    service.addAudit(browserName, origin.host, 'codeServed');
    if (fresh.kind == OtpKind.hotp) {
      await host.advanceBridgeHotp(id);
    }
    final config = service.host.bridgeConfig;
    final browsers = [
      for (final b in config.browsers)
        b.id == current.id ? b.copyWith(lastUsed: service._nowMs()) : b,
    ];
    unawaited(
      service.host.updateBridgeConfig(config.copyWith(browsers: browsers)),
    );
  }

  Future<void> _handleLink(Map decoded, PairedBrowser current) async {
    final service = this.service;
    final host = service.host;
    final origin = parseOrigin(decoded['origin']?.toString() ?? '');
    Future<void> deny(BridgeDenyReason reason) async {
      await send({'t': 'denied', 'reason': reason.wire});
      service.addAudit(browserName, origin?.host ?? '', 'linkDenied');
    }

    if (origin == null) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    if (!host.isUnlocked) {
      await deny(BridgeDenyReason.locked);
      return;
    }
    if (!schemeAllowed(origin.scheme, origin.host)) {
      await deny(BridgeDenyReason.unlinked);
      return;
    }
    final suggested =
        decoded['account']?.toString() ?? decoded['id']?.toString() ?? '';
    final accounts = host.accountsForBridge();
    if (accounts.isEmpty) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    final first =
        accounts.where((a) => a.id == suggested).firstOrNull ?? accounts.first;
    final choice = await service.raisePrompt(
      kind: BridgePromptKind.link,
      browserName: browserName,
      host: origin.host,
      accountId: first.id,
      accountLabel: first.label,
      candidates: [for (final a in accounts) (id: a.id, label: a.label)],
    );
    if (choice == null) {
      await deny(BridgeDenyReason.declined);
      return;
    }
    final account = host.bridgeAccount(choice);
    if (account == null) {
      await deny(BridgeDenyReason.unlinked);
      return;
    }
    final ascii = hostToAscii(origin.host);
    if (!isValidLinkedHost(ascii) && !isValidLinkedHost(origin.host)) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    final linkHost = isValidLinkedHost(ascii)
        ? ascii
        : normalizeHost(origin.host);
    if (account.domains.contains(linkHost)) {
      await send({
        't': 'linked',
        'account': account.id,
        'issuer': account.issuer,
        'name': account.name,
      });
      service.addAudit(browserName, linkHost, 'linked');
      return;
    }
    if (account.domains.length >= 5) {
      await deny(BridgeDenyReason.unsupported);
      return;
    }
    await host.saveBridgeAccount(
      account.copyWith(domains: [...account.domains, linkHost]),
    );
    await send({
      't': 'linked',
      'account': account.id,
      'issuer': account.issuer,
      'name': account.name,
    });
    service.addAudit(browserName, linkHost, 'linked');
  }
}
