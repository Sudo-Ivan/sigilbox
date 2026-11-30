import 'dart:convert';
import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';
import 'package:sigilbox/l10n/ui_message.dart';

Uint8List protoBegin({
  required String deviceName,
  required String account,
  required String encryptedPassword,
  required int timestamp,
}) {
  final device = _Writer()
    ..string(1, deviceName)
    ..varintField(2, 3);
  return (_Writer()
        ..string(1, deviceName)
        ..string(2, account)
        ..string(3, encryptedPassword)
        ..varintField(4, timestamp)
        ..varintField(6, 3)
        ..varintField(7, 1)
        ..string(8, 'Mobile')
        ..payload(9, device.bytes))
      .bytes;
}

Uint8List protoGuard({
  required BigInt clientId,
  required BigInt steamId,
  required String code,
  required int kind,
}) {
  return (_Writer()
        ..varintField(1, clientId)
        ..fixed64(2, steamId)
        ..string(3, code)
        ..varintField(4, kind))
      .bytes;
}

Uint8List protoPoll({required BigInt clientId, required Uint8List requestId}) {
  return (_Writer()
        ..varintField(1, clientId)
        ..payload(2, requestId))
      .bytes;
}

SteamBegin parseBegin(Uint8List body) {
  final fields = _read(body);
  var clientId = BigInt.zero;
  var requestId = Uint8List(0);
  var steamId = BigInt.zero;
  var interval = const Duration(seconds: 1);
  var guard = SteamGuardKind.none;
  var message = '';
  for (final field in fields) {
    switch (field.number) {
      case 1:
        clientId = field.value;
      case 2:
        requestId = field.raw;
      case 3:
        if (field.wire == 5) {
          final seconds = _float32(field.value.toInt());
          if (seconds > 0) {
            interval = Duration(milliseconds: (seconds * 1000).round());
          }
        }
      case 4:
        final kind = _guardKind(field.raw);
        if (kind == SteamGuardKind.email) {
          guard = kind;
        } else if (kind == SteamGuardKind.device &&
            guard != SteamGuardKind.email) {
          guard = kind;
        } else if (kind == SteamGuardKind.approve &&
            guard == SteamGuardKind.none) {
          guard = kind;
        }
      case 5:
        steamId = field.value;
      case 8:
        message = _clean(utf8.decode(field.raw, allowMalformed: true));
    }
  }
  if (interval < const Duration(milliseconds: 200)) {
    interval = const Duration(milliseconds: 200);
  }
  if (interval > const Duration(seconds: 5)) {
    interval = const Duration(seconds: 5);
  }
  if (clientId == BigInt.zero || requestId.isEmpty || steamId == BigInt.zero) {
    throw SteamException(
      message.isEmpty
          ? const UiMessage('steamSigninRejectedGeneric')
          : UiMessage('steamServerMessage', {'detail': message}),
    );
  }
  return SteamBegin(
    clientId: clientId,
    requestId: requestId,
    steamId: steamId,
    guard: guard,
    interval: interval,
    message: message,
  );
}

Uint8List protoAddAuthenticator({
  required BigInt steamId,
  required String deviceId,
  int authenticatorTime = 0,
}) {
  final writer = _Writer()
    ..fixed64(1, steamId)
    ..varintField(4, 1)
    ..string(5, deviceId)
    ..string(6, '1')
    ..varintField(8, 2);
  if (authenticatorTime > 0) writer.varintField(2, authenticatorTime);
  return writer.bytes;
}

Uint8List protoFinalizeAuthenticator({
  required BigInt steamId,
  required String code,
  required int time,
  required String activationCode,
}) {
  return (_Writer()
        ..fixed64(1, steamId)
        ..string(2, code)
        ..varintField(3, time)
        ..string(4, activationCode)
        ..varintField(6, 1))
      .bytes;
}

class SteamAdded {
  SteamAdded({
    required this.sharedSecret,
    required this.identitySecret,
    required this.revocationCode,
    required this.serial,
    required this.name,
    required this.serverTime,
    required this.status,
  });

  final Uint8List sharedSecret;
  final Uint8List identitySecret;
  final String revocationCode;
  final String serial;
  final String name;
  final int serverTime;
  final int status;
}

class SteamFinalizeResult {
  SteamFinalizeResult({
    required this.success,
    required this.wantMore,
    required this.serverTime,
    required this.status,
  });

  final bool success;
  final bool wantMore;
  final int serverTime;
  final int status;
}

SteamAdded parseAddedAuthenticator(Uint8List body) {
  Uint8List? shared;
  Uint8List? identity;
  var revocation = '';
  var serial = '';
  var name = '';
  var serverTime = 0;
  var status = 0;
  for (final field in _read(body)) {
    switch (field.number) {
      case 1:
        shared = field.raw;
      case 2:
        serial = field.value.toString();
      case 3:
        revocation = utf8.decode(field.raw);
      case 5:
        serverTime = field.value.toInt();
      case 6:
        name = utf8.decode(field.raw).trim();
      case 8:
        identity = field.raw;
      case 10:
        status = field.value.toInt();
    }
  }
  if (shared == null ||
      shared.isEmpty ||
      identity == null ||
      identity.isEmpty) {
    throw const SteamException(UiMessage('steamAuthResponseRejected'));
  }
  return SteamAdded(
    sharedSecret: shared,
    identitySecret: identity,
    revocationCode: revocation.trim(),
    serial: RegExp(r'^[0-9]{1,32}$').hasMatch(serial) ? serial : '',
    name: name,
    serverTime: serverTime,
    status: status,
  );
}

SteamFinalizeResult parseFinalizeAuthenticator(Uint8List body) {
  var success = false;
  var wantMore = false;
  var serverTime = 0;
  var status = 0;
  for (final field in _read(body)) {
    switch (field.number) {
      case 1:
        success = field.value != BigInt.zero;
      case 2:
        wantMore = field.value != BigInt.zero;
      case 3:
        serverTime = field.value.toInt();
      case 4:
        status = field.value.toInt();
    }
  }
  return SteamFinalizeResult(
    success: success,
    wantMore: wantMore,
    serverTime: serverTime,
    status: status,
  );
}

Uint8List protoAuthSessionInfo(BigInt clientId) {
  return (_Writer()..varintField(1, clientId)).bytes;
}

Uint8List protoMobileConfirmation({
  required int version,
  required BigInt clientId,
  required BigInt steamId,
  required List<int> signature,
  required bool confirm,
  required int persistence,
}) {
  return (_Writer()
        ..varintField(1, version)
        ..varintField(2, clientId)
        ..fixed64(3, steamId)
        ..payload(4, signature)
        ..varintField(5, confirm ? 1 : 0)
        ..varintField(6, persistence))
      .bytes;
}

SteamQrDetails parseAuthSessionInfo(Uint8List body) {
  var version = 0;
  var ip = '';
  var city = '';
  var state = '';
  var country = '';
  var device = '';
  var platform = 0;
  var history = 0;
  var locationMismatch = false;
  var highUsage = false;
  var persistence = 1;
  for (final field in _read(body)) {
    switch (field.number) {
      case 1:
        ip = _ip(field.raw);
      case 3:
        city = _place(field.raw);
      case 4:
        state = _place(field.raw);
      case 5:
        country = _place(field.raw);
      case 6:
        final value = field.value.toInt();
        platform = value >= 0 && value <= 3 ? value : 0;
      case 7:
        device = _label(field.raw, 60);
      case 8:
        final value = field.value.toInt();
        if (value > 0 && value < 16) version = value;
      case 9:
        final value = field.value.toInt();
        history = value >= 0 && value <= 2 ? value : 0;
      case 10:
        locationMismatch = field.value != BigInt.zero;
      case 11:
        highUsage = field.value != BigInt.zero;
      case 12:
        final value = field.value.toInt();
        if (value == 0 || value == 1) persistence = value;
    }
  }
  return SteamQrDetails(
    version: version,
    ip: ip,
    city: city,
    state: state,
    country: country,
    device: device,
    platform: platform,
    history: history,
    locationMismatch: locationMismatch,
    highUsage: highUsage,
    persistence: persistence,
  );
}

String _ip(Uint8List raw) {
  final text = utf8.decode(raw, allowMalformed: true).trim();
  if (text.isEmpty || text.length > 45) return '';
  if (!RegExp(r'^[0-9a-fA-F:.]+$').hasMatch(text)) return '';
  return text;
}

String _place(Uint8List raw) {
  final text = utf8.decode(raw, allowMalformed: true).trim();
  if (text.isEmpty || text.length > 40) return '';
  if (!RegExp(r"^[\p{L}\p{N} .,'-]+$", unicode: true).hasMatch(text)) {
    return '';
  }
  return text;
}

String _label(Uint8List raw, int max) {
  final text = utf8
      .decode(raw, allowMalformed: true)
      .replaceAll(RegExp(r'[\u0000-\u001f\u007f]'), ' ')
      .trim();
  if (text.isEmpty || text.length > max) return '';
  return text;
}

SteamTokens parsePoll(Uint8List body) {
  var access = '';
  var refresh = '';
  var name = '';
  for (final field in _read(body)) {
    switch (field.number) {
      case 3:
        refresh = utf8.decode(field.raw);
      case 4:
        access = utf8.decode(field.raw);
      case 6:
        name = utf8.decode(field.raw).trim();
    }
  }
  return SteamTokens(access: access, refresh: refresh, accountName: name);
}

int guardCode(SteamGuardKind kind) => switch (kind) {
  SteamGuardKind.email => 2,
  SteamGuardKind.device => 3,
  _ => 0,
};

class _Field {
  _Field(this.number, this.wire, this.value, this.raw);

  final int number;
  final int wire;
  final BigInt value;
  final Uint8List raw;
}

class _Writer {
  final _builder = BytesBuilder(copy: false);

  Uint8List get bytes => _builder.toBytes();

  void varintField(int field, Object value) {
    _key(field, 0);
    _varint(value is BigInt ? value : BigInt.from(value as int));
  }

  void payload(int field, List<int> data) {
    _key(field, 2);
    _varint(BigInt.from(data.length));
    _builder.add(data);
  }

  void string(int field, String value) => payload(field, utf8.encode(value));

  void fixed64(int field, BigInt value) {
    _key(field, 1);
    final data = ByteData(8);
    final masked = value.toUnsigned(64);
    data.setUint32(
      0,
      (masked & BigInt.from(0xffffffff)).toInt(),
      Endian.little,
    );
    data.setUint32(4, (masked >> 32).toInt(), Endian.little);
    _builder.add(data.buffer.asUint8List());
  }

  void _key(int field, int wire) => _varint(BigInt.from((field << 3) | wire));

  void _varint(BigInt value) {
    var rest = value.toUnsigned(64);
    final mask = BigInt.from(0x7f);
    final cont = BigInt.from(0x80);
    while (rest > mask) {
      _builder.addByte(((rest & mask) | cont).toInt());
      rest >>= 7;
    }
    _builder.addByte(rest.toInt());
  }
}

List<_Field> _read(Uint8List data) {
  final view = ByteData.sublistView(data);
  var offset = 0;
  final out = <_Field>[];
  while (offset < data.length) {
    final key = _uvarint(data, offset);
    offset = key.$2;
    final number = (key.$1 >> 3).toInt();
    final wire = (key.$1 & BigInt.from(7)).toInt();
    if (number <= 0) {
      throw const SteamException(UiMessage('steamResponseRejected'));
    }
    switch (wire) {
      case 0:
        final value = _uvarint(data, offset);
        offset = value.$2;
        out.add(_Field(number, wire, value.$1, Uint8List(0)));
      case 1:
        if (offset + 8 > data.length) {
          throw const SteamException(UiMessage('steamResponseRejected'));
        }
        final low = view.getUint32(offset, Endian.little);
        final high = view.getUint32(offset + 4, Endian.little);
        offset += 8;
        final value = (BigInt.from(high) << 32) | BigInt.from(low);
        out.add(_Field(number, wire, value, Uint8List(0)));
      case 2:
        final encoded = _uvarint(data, offset);
        offset = encoded.$2;
        final length = encoded.$1.toInt();
        if (length > data.length - offset || length > (1 << 20)) {
          throw const SteamException(UiMessage('steamResponseRejected'));
        }
        final raw = Uint8List.fromList(data.sublist(offset, offset + length));
        offset += length;
        out.add(_Field(number, wire, BigInt.zero, raw));
      case 5:
        if (offset + 4 > data.length) {
          throw const SteamException(UiMessage('steamResponseRejected'));
        }
        final value = view.getUint32(offset, Endian.little);
        offset += 4;
        out.add(_Field(number, wire, BigInt.from(value), Uint8List(0)));
      default:
        throw const SteamException(UiMessage('steamResponseRejected'));
    }
  }
  return out;
}

(BigInt, int) _uvarint(Uint8List data, int offset) {
  var value = BigInt.zero;
  var shift = 0;
  var cursor = offset;
  while (cursor < data.length && shift <= 63) {
    final byte = data[cursor];
    cursor += 1;
    value |= BigInt.from(byte & 0x7f) << shift;
    if (byte & 0x80 == 0) return (value, cursor);
    shift += 7;
  }
  throw const SteamException(UiMessage('steamResponseRejected'));
}

double _float32(int bits) {
  return (ByteData(
    4,
  )..setUint32(0, bits, Endian.little)).getFloat32(0, Endian.little);
}

SteamGuardKind _guardKind(Uint8List raw) {
  for (final field in _read(raw)) {
    if (field.number == 1 && field.wire == 0) {
      return switch (field.value.toInt()) {
        2 => SteamGuardKind.email,
        3 => SteamGuardKind.device,
        4 => SteamGuardKind.approve,
        _ => SteamGuardKind.none,
      };
    }
  }
  return SteamGuardKind.none;
}

String _clean(String value) {
  final text = value.replaceAll('\n', ' ').trim();
  if (text.length > 120) return text.substring(0, 120);
  if (text.contains(RegExp(r'[\r;]'))) return '';
  return text;
}
