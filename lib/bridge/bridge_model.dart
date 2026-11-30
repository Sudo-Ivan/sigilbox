import 'dart:convert';

enum Comfort { ask, active, unlocked }

enum BridgeDenyReason {
  locked('locked'),
  declined('declined'),
  inactive('inactive'),
  unlinked('unlinked'),
  rate('rate'),
  unsupported('unsupported');

  const BridgeDenyReason(this.wire);
  final String wire;
}

const maxPairedBrowsers = 20;
const bridgeDefaultPort = 47892;

class PairedBrowser {
  const PairedBrowser({
    required this.id,
    required this.name,
    required this.browser,
    required this.pub,
    required this.comfort,
    required this.createdAt,
    this.lastUsed = 0,
    this.beaconKey = '',
  });

  final String id;
  final String name;
  final String browser;
  final String pub;
  final Comfort comfort;
  final int createdAt;
  final int lastUsed;
  final String beaconKey;

  PairedBrowser copyWith({
    String? name,
    Comfort? comfort,
    int? lastUsed,
    String? beaconKey,
  }) {
    return PairedBrowser(
      id: id,
      name: name ?? this.name,
      browser: browser,
      pub: pub,
      comfort: comfort ?? this.comfort,
      createdAt: createdAt,
      lastUsed: lastUsed ?? this.lastUsed,
      beaconKey: beaconKey ?? this.beaconKey,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'browser': browser,
    'pub': pub,
    'comfort': comfort.name,
    'createdAt': createdAt,
    if (lastUsed > 0) 'lastUsed': lastUsed,
    if (beaconKey.isNotEmpty) 'beaconKey': beaconKey,
  };

  static PairedBrowser? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, Object?>.from(raw);
    final id = json['id']?.toString() ?? '';
    final pub = json['pub']?.toString() ?? '';
    if (id.isEmpty || id.length > 40 || pub.isEmpty || pub.length > 64) {
      return null;
    }
    try {
      if (base64Decode(pub).length != 32) return null;
    } catch (_) {
      return null;
    }
    final browser = json['browser']?.toString() ?? '';
    if (browser != 'firefox' && browser != 'chrome') return null;
    var name = json['name']?.toString() ?? '';
    if (name.length > 60) name = name.substring(0, 60);
    final comfort = Comfort.values.asNameMap()[json['comfort']?.toString()];
    return PairedBrowser(
      id: id,
      name: name,
      browser: browser,
      pub: pub,
      comfort: comfort ?? Comfort.ask,
      createdAt: _int(json['createdAt']),
      lastUsed: _int(json['lastUsed']),
      beaconKey: json['beaconKey']?.toString() ?? '',
    );
  }
}

class BridgeConfig {
  const BridgeConfig({
    this.enabled = false,
    this.local = true,
    this.lan = false,
    this.relay = false,
    this.port = bridgeDefaultPort,
    this.relayUrl = '',
    this.identityPriv = '',
    this.identityPub = '',
    this.browsers = const [],
  });

  static const empty = BridgeConfig(enabled: false);

  final bool enabled;
  final bool local;
  final bool lan;
  final bool relay;
  final int port;
  final String relayUrl;
  final String identityPriv;
  final String identityPub;
  final List<PairedBrowser> browsers;

  bool get hasIdentity => identityPriv.isNotEmpty && identityPub.isNotEmpty;

  BridgeConfig copyWith({
    bool? enabled,
    bool? local,
    bool? lan,
    bool? relay,
    int? port,
    String? relayUrl,
    String? identityPriv,
    String? identityPub,
    List<PairedBrowser>? browsers,
  }) {
    return BridgeConfig(
      enabled: enabled ?? this.enabled,
      local: local ?? this.local,
      lan: lan ?? this.lan,
      relay: relay ?? this.relay,
      port: port ?? this.port,
      relayUrl: relayUrl ?? this.relayUrl,
      identityPriv: identityPriv ?? this.identityPriv,
      identityPub: identityPub ?? this.identityPub,
      browsers: browsers ?? this.browsers,
    );
  }

  Map<String, Object?> toJson() => {
    'enabled': enabled,
    'local': local,
    'lan': lan,
    'relay': relay,
    'port': port,
    if (relayUrl.isNotEmpty) 'relayUrl': relayUrl,
    if (identityPriv.isNotEmpty) 'identityPriv': identityPriv,
    if (identityPub.isNotEmpty) 'identityPub': identityPub,
    if (browsers.isNotEmpty)
      'browsers': browsers.map((b) => b.toJson()).toList(),
  };

  static BridgeConfig fromJson(Object? raw) {
    if (raw is! Map) return BridgeConfig.empty;
    final json = Map<String, Object?>.from(raw);
    var relayUrl = json['relayUrl']?.toString() ?? '';
    if (relayUrl.length > 200) relayUrl = relayUrl.substring(0, 200);
    var port = _int(json['port']);
    if (port < 1024 || port > 65535) port = bridgeDefaultPort;
    final browsers = <PairedBrowser>[
      for (final item
          in json['browsers'] is List ? json['browsers'] as List : const [])
        ?PairedBrowser.fromJson(item),
    ];
    return BridgeConfig(
      enabled: json['enabled'] == true,
      local: json['local'] != false,
      lan: json['lan'] == true,
      relay: json['relay'] == true,
      port: port,
      relayUrl: relayUrl,
      identityPriv: json['identityPriv']?.toString() ?? '',
      identityPub: json['identityPub']?.toString() ?? '',
      browsers: browsers.length > maxPairedBrowsers
          ? browsers.sublist(0, maxPairedBrowsers)
          : browsers,
    );
  }
}

int _int(Object? value) {
  if (value is num && value.isFinite) {
    return value.toInt() < 0 ? 0 : value.toInt();
  }
  return 0;
}

String? validateRelayUrl(String raw) {
  final text = raw.trim();
  if (text.isEmpty) return 'Enter the relay address';
  final uri = Uri.tryParse(text);
  if (uri == null || uri.host.isEmpty || uri.path.length > 1) {
    return 'That is not a valid relay address';
  }
  if (uri.scheme == 'wss') return null;
  if (uri.scheme == 'ws' && isPrivateHost(uri.host)) return null;
  return 'Use wss://, or ws:// only for a private or loopback host';
}

bool isPrivateHost(String host) {
  final lower = host.toLowerCase();
  if (lower == 'localhost') return true;
  if (lower.contains(':')) {
    if (lower == '::1' || lower == '[::1]') return true;
    final first = lower.replaceAll(RegExp(r'[\[\]]'), '').split(':').first;
    final value = int.tryParse(first, radix: 16) ?? 0xffff;
    if ((value & 0xfe00) == 0xfc00) return true;
    if ((value & 0xffc0) == 0xfe80) return true;
    return false;
  }
  final parts = lower.split('.');
  if (parts.length != 4) return false;
  final octets = parts.map(int.tryParse).toList();
  if (octets.any((o) => o == null || o < 0 || o > 255)) return false;
  final a = octets[0]!;
  final b = octets[1]!;
  if (a == 10 || a == 127) return true;
  if (a == 172 && b >= 16 && b <= 31) return true;
  if (a == 192 && b == 168) return true;
  if (a == 169 && b == 254) return true;
  return false;
}
