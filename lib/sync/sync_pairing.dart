part of 'sync_service.dart';

extension SyncPairing on SyncService {
  Future<PairingOffer> hostPairing() async {
    if (_hosting != null) throw StateError('pairing already active');
    final config = host.syncConfig;
    if (!host.isUnlocked || config.identity == null) {
      throw StateError('not ready');
    }
    if (!_networkReady) throw StateError('no usable network');
    final wordlist = await loadPairingWordlist();
    final words = generatePairingWords(wordlist);
    final secret = decodePairingWords(words, wordlist);
    final psk = await pairingPsk(secret);
    final identity = await _identity();
    if (identity == null) throw StateError('no identity');
    _pairingPsk = psk;
    _pairingSession = PairingSession(
      identity: identity,
      psk: psk,
      lifetime: pairingLifetime,
    );
    _pairingListener = await transport.listen(network.address);
    final handle = PairingOffer();
    handle.words = words;
    handle.qrPayload = buildPairingUri(words, [
      (host: network.address, port: _pairingListener!.port),
    ]);
    handle.expiresAt = clock.nowMs() + pairingLifetime.inMilliseconds;
    _hosting = handle;
    _pairingSub = _pairingListener!.inbound.listen((conn) {
      unawaited(_pairingSub?.cancel());
      _pairingSub = null;
      unawaited(_acceptPairing(conn, handle));
    });
    handle.onCancel = () => _endPairingHost(handle, SyncError.cancelled);
    unawaited(() async {
      await Future<void>.delayed(pairingLifetime);
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.pairingExpired);
      }
    }());
    if (!_running) await _ensureRunning();
    return handle;
  }

  Future<void> _closePairingListener() async {
    final listener = _pairingListener;
    _pairingListener = null;
    await listener?.close();
  }

  Future<void> _endPairingHost(PairingHandle handle, SyncError error) async {
    if (_hosting != handle) return;
    _hosting = null;
    _pairingPsk = null;
    _pairingSession = null;
    await _pairingSub?.cancel();
    _pairingSub = null;
    await _closePairingListener();
    handle.emit(PairingEvent(PairingEventType.failed, error: error));
    handle.close();
    await _evaluate();
  }

  Future<void> _acceptPairing(
    InboundConnection conn,
    PairingHandle handle,
  ) async {
    final session = _pairingSession;
    if (session == null) {
      unawaited(conn.pipe.close());
      return;
    }
    try {
      final channel = await session.accept(conn.pipe);
      await _pairingExchange(channel, handle, psk: session.psk);
    } catch (_) {
      unawaited(conn.pipe.close());
      await _endPairingHost(handle, SyncError.pairingFailed);
    }
  }

  Future<PairingAttempt> joinPairing({
    List<String>? words,
    String? qr,
    String? manualAddress,
  }) async {
    if (_joining != null || _hosting != null) {
      throw StateError('pairing already active');
    }
    if (!host.isUnlocked) throw StateError('locked');
    if (!_networkReady) throw StateError('no usable network');
    final wordlist = await loadPairingWordlist();
    List<String> finalWords;
    var addresses = <({String host, int port})>[];
    if (qr != null) {
      final payload = parsePairingUri(qr, wordlist);
      finalWords = payload.words;
      addresses = payload.addresses;
    } else if (words != null) {
      finalWords = words.map((w) => w.trim().toLowerCase()).toList();
      decodePairingWords(finalWords, wordlist);
    } else {
      throw ArgumentError('words or qr required');
    }
    final secret = decodePairingWords(finalWords, wordlist);
    final psk = await pairingPsk(secret);
    if (manualAddress != null) {
      final index = manualAddress.lastIndexOf(':');
      if (index > 0) {
        final port = int.tryParse(manualAddress.substring(index + 1)) ?? 0;
        final hostName = manualAddress.substring(0, index);
        if (port > 0 && port <= 65535) {
          addresses = [(host: hostName, port: port), ...addresses];
        }
      }
    }
    final handle = PairingAttempt();
    handle.words = finalWords;
    handle.expiresAt = clock.nowMs() + pairingLifetime.inMilliseconds;
    _joining = handle;
    _pairingPsk = psk;
    handle.onCancel = () => _endPairingJoin(handle, SyncError.cancelled);
    unawaited(_joinConnect(handle, psk, addresses));
    if (_running) _setStatus(const SyncStatus(SyncStatusKind.searching));
    return handle;
  }

  Future<void> _joinConnect(
    PairingHandle handle,
    Uint8List psk,
    List<({String host, int port})> addresses,
  ) async {
    try {
      SyncPipe? pipe;
      for (final address in addresses) {
        if (_joining != handle) return;
        try {
          pipe = await transport.connect(address.host, address.port);
          break;
        } catch (_) {}
      }
      if (pipe == null) {
        final found = Completer<Beacon>();
        _joinBeaconFound = found;
        try {
          final beacon = await found.future.timeout(scanTimeout);
          if (_joining != handle) return;
          pipe = await transport.connect(beacon.sourceAddress, beacon.tcpPort);
        } finally {
          _joinBeaconFound = null;
        }
      }
      if (_joining != handle) {
        unawaited(pipe.close());
        return;
      }
      final identity = await _identity();
      if (identity == null) throw const SyncChannelException();
      final channel = await syncHandshake(
        pipe: pipe,
        initiator: true,
        identity: identity,
        psk: psk,
      );
      await _pairingExchange(channel, handle, psk: psk);
    } catch (_) {
      if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.pairingFailed);
      }
    }
  }

  Future<void> _endPairingJoin(PairingHandle handle, SyncError error) async {
    if (_joining != handle) return;
    _joining = null;
    _pairingPsk = null;
    handle.emit(PairingEvent(PairingEventType.failed, error: error));
    handle.close();
    if (_running) _setStatus(const SyncStatus(SyncStatusKind.idle));
  }

  Future<void> _pairingExchange(
    SyncChannel channel,
    PairingHandle handle, {
    required Uint8List psk,
  }) async {
    final config = host.syncConfig;
    final incoming = StreamIterator<Uint8List>(channel.messages);
    channel.send(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            't': 'name',
            'name': config.deviceName,
            'id': config.deviceId,
          }),
        ),
      ),
    );
    handle.onConfirm = (ok) {
      try {
        channel.send(
          Uint8List.fromList(
            utf8.encode(jsonEncode({'t': 'confirm', 'ok': ok})),
          ),
        );
      } catch (_) {}
    };
    var connected = false;
    var peerFrameId = '';
    bool? remoteOk;
    final deadline = clock.nowMs() + pairingConfirmTimeout.inMilliseconds;
    try {
      while (!(connected && handle.confirmSent && remoteOk != null)) {
        if (clock.nowMs() > deadline) throw TimeoutException('pairing');
        bool hasNext;
        try {
          hasNext = await incoming.moveNext().timeout(
            const Duration(seconds: 2),
          );
        } on TimeoutException {
          continue;
        }
        if (!hasNext) throw const SyncChannelException();
        final frame = jsonDecode(utf8.decode(incoming.current));
        if (frame is! Map) continue;
        if (frame['t'] == 'name') {
          handle.peerName = frame['name']?.toString() ?? '';
          peerFrameId = frame['id']?.toString() ?? '';
          handle.confirmationNumber = channel.confirmation;
          connected = true;
          handle.emit(
            PairingEvent(
              PairingEventType.connected,
              confirmationNumber: channel.confirmation,
              peerName: handle.peerName,
            ),
          );
        } else if (frame['t'] == 'confirm') {
          remoteOk = frame['ok'] == true;
        }
      }
    } catch (_) {
      unawaited(channel.close());
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.pairingFailed);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.pairingFailed);
      }
      return;
    }
    final localOk = await handle.confirmation;
    if (localOk != true || remoteOk != true) {
      unawaited(channel.close());
      final error = localOk == false || remoteOk == false
          ? SyncError.cancelled
          : SyncError.pairingFailed;
      if (_hosting == handle) {
        await _endPairingHost(handle, error);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, error);
      }
      return;
    }
    try {
      final peerId = await _pinPeer(channel, handle, psk, peerFrameId);
      unawaited(_firstSync(channel, peerId));
      handle.emit(PairingEvent(PairingEventType.succeeded));
      if (_hosting == handle) {
        _hosting = null;
        _pairingPsk = null;
        _pairingSession = null;
        unawaited(_closePairingListener());
      } else if (_joining == handle) {
        _joining = null;
        _pairingPsk = null;
      }
      handle.close();
      if (_running) _setStatus(const SyncStatus(SyncStatusKind.idle));
      _changed();
    } catch (_) {
      if (_hosting == handle) {
        await _endPairingHost(handle, SyncError.internal);
      } else if (_joining == handle) {
        await _endPairingJoin(handle, SyncError.internal);
      }
    }
  }

  Future<String> _pinPeer(
    SyncChannel channel,
    PairingHandle handle,
    Uint8List psk,
    String peerFrameId,
  ) async {
    final config = host.syncConfig;
    final myPub = base64Decode(config.identity!.pub);
    final key = await peerBeaconKey(
      psk,
      Uint8List.fromList(myPub),
      channel.peerPub,
    );
    final peerId = peerFrameId.isEmpty
        ? hexEncode(channel.peerPub)
        : peerFrameId;
    final peer = SyncPeer(
      id: peerId,
      name: handle.peerName ?? '',
      pub: base64Encode(channel.peerPub),
      addedAt: clock.nowMs(),
      beaconKey: base64Encode(key),
    );
    final peers = [
      ...host.syncConfig.peers.where((p) => p.id != peer.id),
      peer,
    ];
    await host.updateSyncConfig(host.syncConfig.copyWith(peers: peers));
    return peer.id;
  }

  Future<void> _firstSync(SyncChannel channel, String peerId) async {
    final peer = host.syncConfig.peers.where((p) => p.id == peerId).firstOrNull;
    if (peer == null) return;
    await _runSession(channel, peer, true);
  }
}
