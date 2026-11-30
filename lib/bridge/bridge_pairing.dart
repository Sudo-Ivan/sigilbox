part of 'bridge_service.dart';

extension BridgePairing on BridgeService {
  Future<BridgePairingOffer> hostPairing() async {
    if (_pairing != null) throw StateError('pairing already active');
    if (!host.isUnlocked) throw StateError('locked');
    final identity = await _identity();
    if (identity == null) throw StateError('no identity');
    final wordlist = await loadPairingWordlist();
    final words = generatePairingWords(wordlist);
    final secret = decodePairingWords(words, wordlist);
    final psk = await pairingPsk(secret);
    _pairingSession = PairingSession(
      identity: identity,
      psk: psk,
      lifetime: pairingLifetime,
    );
    final handle = BridgePairingOffer();
    handle.words = words;
    final config = host.bridgeConfig;
    final lanListener = _lanListener;
    final useLan =
        config.lan && lanListener != null && network.address.isNotEmpty;
    final address = useLan ? network.address : '127.0.0.1';
    final port = useLan
        ? lanListener.port
        : (_localListener?.port ?? config.port);
    final printable = address.contains(':') ? '[$address]' : address;
    handle.qrPayload = buildBridgePairingUri(words, 'ws://$printable:$port');
    handle.expiresAt = _nowMs() + pairingLifetime.inMilliseconds;
    _pairing = handle;
    handle.onCancel = () async {
      await _endPairing(handle, cancelled: true);
    };
    _pairingExpiry = Timer(pairingLifetime, () {
      unawaited(_endPairing(handle, expired: true));
    });
    _changed();
    return handle;
  }

  Future<void> _endPairing(
    BridgePairingOffer? handle, {
    bool cancelled = false,
    bool expired = false,
  }) async {
    if (handle != null && _pairing != handle) return;
    final current = _pairing;
    _pairing = null;
    _pairingSession = null;
    _pairingExpiry?.cancel();
    _pairingExpiry = null;
    if (current != null && !cancelled) {
      current.emit(
        BridgePairingEvent(
          expired
              ? BridgePairingEventType.expired
              : BridgePairingEventType.failed,
        ),
      );
    }
    current?.close();
    _changed();
  }

  Future<void> _finishPairing(
    _BridgeSession session,
    String browserType,
    String name,
  ) async {
    final handle = _pairing;
    final pskSession = _pairingSession;
    if (handle == null || pskSession == null) {
      unawaited(session.close());
      return;
    }
    handle.confirmationNumber = session.channel.confirmation;
    handle.peerName = name;
    handle.emit(
      BridgePairingEvent(
        BridgePairingEventType.connected,
        confirmationNumber: session.channel.confirmation,
        peerName: name,
      ),
    );
    _changed();
    var localOk = false;
    try {
      localOk = await handle.confirmation.timeout(pairingConfirmTimeout);
    } catch (_) {
      localOk = false;
    }
    if (!localOk) {
      unawaited(session.close());
      await _endPairing(handle, cancelled: true);
      return;
    }
    final pub = session.channel.peerPub;
    final browserId = hexEncode(pub);
    final beacon = await peerBeaconKey(
      pskSession.psk,
      Uint8List.fromList(base64Decode(host.bridgeConfig.identityPub)),
      pub,
    );
    final browser = PairedBrowser(
      id: browserId.length > 16 ? browserId.substring(0, 16) : browserId,
      name: name.length > 60 ? name.substring(0, 60) : name,
      browser: browserType == 'firefox' ? 'firefox' : 'chrome',
      pub: base64Encode(pub),
      comfort: Comfort.ask,
      createdAt: _nowMs(),
      beaconKey: base64Encode(beacon),
    );
    final config = host.bridgeConfig;
    final browsers = [
      ...config.browsers.where((b) => b.id != browser.id),
      browser,
    ];
    await host.updateBridgeConfig(config.copyWith(browsers: browsers));
    session.browser = browser;
    handle.emit(BridgePairingEvent(BridgePairingEventType.succeeded));
    _pairing = null;
    _pairingSession = null;
    _pairingExpiry?.cancel();
    _pairingExpiry = null;
    handle.close();
    unawaited(_evaluate());
    _changed();
  }
}
