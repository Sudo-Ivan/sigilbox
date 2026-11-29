import 'dart:convert';
import 'dart:typed_data';

import 'package:sigilbox/steam/steam_types.dart';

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
      message.isEmpty ? 'Steam rejected the sign-in' : message,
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
    if (number <= 0) throw const SteamException('Steam response was rejected');
    switch (wire) {
      case 0:
        final value = _uvarint(data, offset);
        offset = value.$2;
        out.add(_Field(number, wire, value.$1, Uint8List(0)));
      case 1:
        if (offset + 8 > data.length) {
          throw const SteamException('Steam response was rejected');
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
          throw const SteamException('Steam response was rejected');
        }
        final raw = Uint8List.fromList(data.sublist(offset, offset + length));
        offset += length;
        out.add(_Field(number, wire, BigInt.zero, raw));
      case 5:
        if (offset + 4 > data.length) {
          throw const SteamException('Steam response was rejected');
        }
        final value = view.getUint32(offset, Endian.little);
        offset += 4;
        out.add(_Field(number, wire, BigInt.from(value), Uint8List(0)));
      default:
        throw const SteamException('Steam response was rejected');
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
  throw const SteamException('Steam response was rejected');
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
