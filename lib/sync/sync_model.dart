enum SyncError {
  notEnabled('Sync is turned off'),
  locked('Unlock the vault to sync'),
  noNetwork('No network is available'),
  networkNotAllowed('This network is not trusted for sync'),
  peerNotFound('The other device was not found'),
  peerUnreachable('The other device could not be reached'),
  authFailed('The other device could not be verified'),
  versionMismatch('The other device runs an incompatible version'),
  timeout('The sync timed out'),
  tooLarge('The sync data was too large'),
  mergeNeedsConfirm('The sync wants to delete many accounts'),
  pairingExpired('The pairing code expired'),
  pairingFailed('The pairing code did not match'),
  cancelled('The sync was cancelled'),
  internal('The sync failed');

  const SyncError(this.message);
  final String message;
}

class SyncPeer {
  const SyncPeer({
    required this.id,
    required this.name,
    required this.pub,
    required this.addedAt,
    this.lastSync = 0,
    this.lastResult = '',
    this.beaconKey = '',
  });

  final String id;
  final String name;
  final String pub;
  final int addedAt;
  final int lastSync;
  final String lastResult;
  final String beaconKey;

  SyncPeer copyWith({String? name, int? lastSync, String? lastResult}) {
    return SyncPeer(
      id: id,
      name: name ?? this.name,
      pub: pub,
      addedAt: addedAt,
      lastSync: lastSync ?? this.lastSync,
      lastResult: lastResult ?? this.lastResult,
      beaconKey: beaconKey,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'pub': pub,
    'addedAt': addedAt,
    if (lastSync > 0) 'lastSync': lastSync,
    if (lastResult.isNotEmpty) 'lastResult': lastResult,
    if (beaconKey.isNotEmpty) 'beaconKey': beaconKey,
  };

  static SyncPeer? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = json['id']?.toString() ?? '';
    final pub = json['pub']?.toString() ?? '';
    if (id.isEmpty || pub.isEmpty) return null;
    return SyncPeer(
      id: id,
      name: (json['name']?.toString() ?? '').length > 40
          ? json['name'].toString().substring(0, 40)
          : json['name']?.toString() ?? '',
      pub: pub,
      addedAt: _int(json['addedAt']),
      lastSync: _int(json['lastSync']),
      lastResult: json['lastResult']?.toString() ?? '',
      beaconKey: json['beaconKey']?.toString() ?? '',
    );
  }
}

class SyncNetwork {
  const SyncNetwork({required this.label, required this.fp});

  final String label;
  final String fp;

  Map<String, Object?> toJson() => {'label': label, 'fp': fp};

  static SyncNetwork? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final fp = json['fp']?.toString() ?? '';
    if (fp.isEmpty) return null;
    final label = json['label']?.toString() ?? '';
    return SyncNetwork(
      label: label.length > 40 ? label.substring(0, 40) : label,
      fp: fp,
    );
  }
}

class SyncIdentity {
  const SyncIdentity({required this.priv, required this.pub});

  final String priv;
  final String pub;

  Map<String, Object?> toJson() => {'priv': priv, 'pub': pub};

  static SyncIdentity? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final priv = json['priv']?.toString() ?? '';
    final pub = json['pub']?.toString() ?? '';
    if (priv.isEmpty || pub.isEmpty) return null;
    return SyncIdentity(priv: priv, pub: pub);
  }
}

class SyncConfig {
  const SyncConfig({
    this.enabled = false,
    this.auto = false,
    this.deviceId = '',
    this.deviceName = '',
    this.identity,
    this.peers = const [],
    this.networks = const [],
  });

  static const empty = SyncConfig();

  final bool enabled;
  final bool auto;
  final String deviceId;
  final String deviceName;
  final SyncIdentity? identity;
  final List<SyncPeer> peers;
  final List<SyncNetwork> networks;

  SyncConfig copyWith({
    bool? enabled,
    bool? auto,
    String? deviceId,
    String? deviceName,
    SyncIdentity? identity,
    List<SyncPeer>? peers,
    List<SyncNetwork>? networks,
  }) {
    return SyncConfig(
      enabled: enabled ?? this.enabled,
      auto: auto ?? this.auto,
      deviceId: deviceId ?? this.deviceId,
      deviceName: deviceName ?? this.deviceName,
      identity: identity ?? this.identity,
      peers: peers ?? this.peers,
      networks: networks ?? this.networks,
    );
  }

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'auto': auto,
    if (deviceId.isNotEmpty) 'deviceId': deviceId,
    if (deviceName.isNotEmpty) 'deviceName': deviceName,
    if (identity != null) 'identity': identity!.toJson(),
    if (peers.isNotEmpty) 'peers': peers.map((peer) => peer.toJson()).toList(),
    if (networks.isNotEmpty)
      'networks': networks.map((network) => network.toJson()).toList(),
  };

  static SyncConfig fromJson(Object? raw) {
    if (raw is! Map) return SyncConfig.empty;
    final json = Map<String, Object?>.from(raw);
    final name = json['deviceName']?.toString() ?? '';
    return SyncConfig(
      enabled: json['enabled'] == true,
      auto: json['auto'] == true,
      deviceId: json['deviceId']?.toString() ?? '',
      deviceName: name.length > 40 ? name.substring(0, 40) : name,
      identity: SyncIdentity.fromJson(json['identity']),
      peers: [
        for (final item
            in json['peers'] is List ? json['peers'] as List : const [])
          ?SyncPeer.fromJson(item),
      ],
      networks: [
        for (final item
            in json['networks'] is List ? json['networks'] as List : const [])
          ?SyncNetwork.fromJson(item),
      ],
    );
  }
}

int _int(Object? value) {
  if (value is int) return value < 0 ? 0 : value;
  if (value is num && value.isFinite) {
    return value.toInt() < 0 ? 0 : value.toInt();
  }
  return 0;
}
