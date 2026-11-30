part of 'importers.dart';

List<Account> _fromUri(String raw) {
  final uri = Uri.parse(raw.trim());
  if (uri.scheme.toLowerCase() == 'otpauth-migration') {
    final data = uri.queryParameters['data'] ?? '';
    if (data.isEmpty) {
      throw const ImportException(UiMessage('importMigrationNoData'));
    }
    return _migration(decodeBase64Loose(data));
  }
  if (uri.scheme.toLowerCase() != 'otpauth') {
    throw const ImportException(UiMessage('importNotOtpauth'));
  }
  final secret = uri.queryParameters['secret'] ?? '';
  if (secret.isEmpty) throw const ImportException(UiMessage('importNoSecret'));
  final host = uri.host.toLowerCase();
  final label = Uri.decodeComponent(
    uri.path.startsWith('/') ? uri.path.substring(1) : uri.path,
  );
  final parts = label.split(':');
  final pathIssuer = parts.length > 1 ? parts.first : '';
  final pathName = parts.length > 1 ? parts.sublist(1).join(':') : parts.first;
  final issuer = uri.queryParameters['issuer'] ?? pathIssuer;
  final encoder = uri.queryParameters['encoder']?.toLowerCase();
  final explicitDigits = uri.queryParameters['digits'];
  final steam =
      host == 'steam' ||
      encoder == 'steam' ||
      (issuer.toLowerCase() == 'steam' &&
          (explicitDigits == null || explicitDigits == '5'));
  final kind = host == 'hotp'
      ? OtpKind.hotp
      : steam
      ? OtpKind.steam
      : OtpKind.totp;
  return [
    normalizeDraft(
      issuer: issuer,
      name: pathName,
      secret: secret,
      kind: kind,
      algorithm: _algo(uri.queryParameters['algorithm']),
      digits: kind == OtpKind.steam
          ? 5
          : _asInt(uri.queryParameters['digits'], 6),
      period: kind == OtpKind.steam
          ? 30
          : _asInt(uri.queryParameters['period'], 30),
      counter: _asInt(uri.queryParameters['counter'], 0),
      group: '',
      sort: 0,
      note: '',
    ),
  ];
}

List<Account> _migration(Uint8List data) {
  final reader = _Proto(data);
  final accounts = <Account>[];
  while (!reader.done) {
    if (accounts.length >= 2000) {
      throw const FormatException('too many entries');
    }
    final key = reader.varint();
    final field = key >> 3;
    final wire = key & 7;
    if (field == 1 && wire == 2) {
      accounts.add(_otpParameters(reader.bytes()));
    } else {
      reader.skip(wire);
    }
  }
  if (accounts.isEmpty) {
    throw const ImportException(UiMessage('importMigrationNoAccounts'));
  }
  return accounts;
}

Account _otpParameters(Uint8List data) {
  final reader = _Proto(data);
  Uint8List? secret;
  var name = '';
  var issuer = '';
  var algorithm = OtpAlgorithm.sha1;
  var digits = 6;
  var hotp = false;
  var counter = 0;
  while (!reader.done) {
    final key = reader.varint();
    final field = key >> 3;
    final wire = key & 7;
    if (field == 1 && wire == 2) {
      secret = reader.bytes();
    } else if (field == 2 && wire == 2) {
      name = utf8.decode(reader.bytes());
    } else if (field == 3 && wire == 2) {
      issuer = utf8.decode(reader.bytes());
    } else if (field == 4 && wire == 0) {
      algorithm = switch (reader.varint()) {
        2 => OtpAlgorithm.sha256,
        3 => OtpAlgorithm.sha512,
        _ => OtpAlgorithm.sha1,
      };
    } else if (field == 5 && wire == 0) {
      digits = reader.varint() == 2 ? 8 : 6;
    } else if (field == 6 && wire == 0) {
      hotp = reader.varint() == 1;
    } else if (field == 7 && wire == 0) {
      counter = reader.varint();
    } else {
      reader.skip(wire);
    }
  }
  if (secret == null || secret.isEmpty) {
    throw const ImportException(UiMessage('importMigrationNoSecret'));
  }
  final parts = name.split(':');
  final pathIssuer = parts.length > 1 ? parts.first : '';
  final pathName = parts.length > 1 ? parts.sublist(1).join(':') : name;
  return normalizeDraft(
    issuer: issuer.isEmpty ? pathIssuer : issuer,
    name: pathName,
    secret: encodeBase32(secret),
    kind: hotp ? OtpKind.hotp : OtpKind.totp,
    algorithm: algorithm,
    digits: digits,
    period: 30,
    counter: counter,
    group: '',
    sort: 0,
    note: '',
  );
}

String? _steamId(Object? value) {
  if (value == null) return null;
  final text = value.toString().replaceAll('"', '').trim();
  if (text.isEmpty || !RegExp(r'^[0-9]{1,20}$').hasMatch(text)) return null;
  return text;
}

OtpAlgorithm _algo(Object? value) {
  switch (value?.toString().toLowerCase()) {
    case 'sha256':
      return OtpAlgorithm.sha256;
    case 'sha512':
      return OtpAlgorithm.sha512;
    default:
      return OtpAlgorithm.sha1;
  }
}

int _asInt(Object? value, int fallback) {
  if (value is num) {
    if (!value.isFinite) return fallback;
    return value.toInt();
  }
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

class _Proto {
  _Proto(this.data);
  final Uint8List data;
  int index = 0;
  bool get done => index >= data.length;

  int varint() {
    var shift = 0;
    var result = 0;
    while (index < data.length && shift < 63) {
      final byte = data[index++];
      result |= (byte & 0x7f) << shift;
      if ((byte & 0x80) == 0) return result;
      shift += 7;
    }
    throw const FormatException('bad varint');
  }

  Uint8List bytes() {
    final length = varint();
    if (length < 0 || length > data.length - index) {
      throw const FormatException('bad length');
    }
    final out = Uint8List.sublistView(data, index, index + length);
    index += length;
    return Uint8List.fromList(out);
  }

  void skip(int wire) {
    switch (wire) {
      case 0:
        varint();
      case 1:
        _advance(8);
      case 2:
        _advance(varint());
      case 5:
        _advance(4);
      default:
        throw const FormatException('bad wire');
    }
  }

  void _advance(int count) {
    if (count < 0 || count > data.length - index) {
      throw const FormatException('bad length');
    }
    index += count;
  }
}

// ---------------------------------------------------------------------------
// Encrypted backup formats of other apps
// ---------------------------------------------------------------------------
