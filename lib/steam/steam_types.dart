import 'package:sigilbox/l10n/ui_message.dart';

import 'dart:typed_data';

class SteamException implements Exception {
  const SteamException(this.message);

  final UiMessage message;

  @override
  String toString() => 'SteamException(${message.code})';
}

class SteamResponse {
  SteamResponse(this.status, this.headers, this.body);

  final int status;
  final Map<String, String> headers;
  final Uint8List body;
}

enum SteamGuardKind { none, email, device, approve }

class SteamBegin {
  SteamBegin({
    required this.clientId,
    required this.requestId,
    required this.steamId,
    required this.guard,
    required this.interval,
    required this.message,
  });

  final BigInt clientId;
  final Uint8List requestId;
  final BigInt steamId;
  final SteamGuardKind guard;
  final Duration interval;
  final String message;
}

class SteamTokens {
  SteamTokens({
    required this.access,
    required this.refresh,
    required this.accountName,
  });

  final String access;
  final String refresh;
  final String accountName;
}

class SteamMaterial {
  SteamMaterial({
    required this.name,
    required this.sharedSecret,
    required this.identitySecret,
    required this.revocationCode,
    required this.serial,
    required this.deviceId,
    required this.steamId,
    required this.accessToken,
    required this.refreshToken,
  });

  final String name;
  final Uint8List sharedSecret;
  final Uint8List identitySecret;
  final String revocationCode;
  final String serial;
  final String deviceId;
  final String steamId;
  final String accessToken;
  final String refreshToken;
}

class SteamQrChallenge {
  const SteamQrChallenge({required this.version, required this.clientId});

  final int version;
  final BigInt clientId;
}

class SteamQrDetails {
  SteamQrDetails({
    required this.version,
    required this.ip,
    required this.city,
    required this.state,
    required this.country,
    required this.device,
    required this.platform,
    required this.history,
    required this.locationMismatch,
    required this.highUsage,
    required this.persistence,
  });

  final int version;
  final String ip;
  final String city;
  final String state;
  final String country;
  final String device;
  final int platform;
  final int history;
  final bool locationMismatch;
  final bool highUsage;
  final int persistence;
}

class SteamQrLogin {
  SteamQrLogin({
    required this.version,
    required this.clientId,
    required this.details,
    required this.accessToken,
  });

  final int version;
  final BigInt clientId;
  final SteamQrDetails details;
  final String accessToken;
}

class SteamConfirmation {
  SteamConfirmation({
    required this.id,
    required this.nonce,
    required this.creator,
    required this.typeName,
    required this.headline,
    required this.type,
  });

  final String id;
  final String nonce;
  final String creator;
  final String typeName;
  final String headline;
  final int type;
}
