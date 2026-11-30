import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:zxing2/qrcode.dart';

/// decodes qr codes from image files with pure dart, so it works on every
/// platform including the browser. heavy work runs in an isolate on the vm
/// and inline on web, where isolates are unavailable.
const maxImageBytes = 20 * 1024 * 1024;
const maxPixels = 40000000;

bool looksLikeImage(Uint8List bytes) {
  if (bytes.length < 4) return false;
  if (bytes[0] == 0x89 && bytes[1] == 0x50) return true; // png
  if (bytes[0] == 0xff && bytes[1] == 0xd8) return true; // jpeg
  if (bytes[0] == 0x47 && bytes[1] == 0x49) return true; // gif
  if (bytes[0] == 0x42 && bytes[1] == 0x4d) return true; // bmp
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45) {
    return true; // riff webp
  }
  return false;
}

/// returns every distinct qr text found in the image, or an empty list when
/// none decode. never throws for bad input.
Future<List<String>> decodeQrStrings(Uint8List bytes) async {
  if (bytes.length > maxImageBytes) return const [];
  try {
    if (kIsWeb) return _decodeAll(bytes);
    return await Isolate.run(() => _decodeAll(bytes));
  } catch (_) {
    try {
      return _decodeAll(bytes);
    } catch (_) {
      return const [];
    }
  }
}

List<String> _decodeAll(Uint8List bytes) {
  img.Decoder.defaultMaxPixels = maxPixels;
  final source = img.decodeImage(bytes);
  if (source == null) return const [];
  if (source.width * source.height > maxPixels) return const [];
  final results = <String>{};
  final base = _fit(source, 1600);
  _scanInto(base, results);

  // rotations help with photos taken sideways or upside down
  for (final angle in [90, 180, 270]) {
    if (results.isNotEmpty) break;
    _scanInto(img.copyRotate(base, angle: angle), results);
  }

  // several codes in one image (google migration exports) usually sit in a
  // loose grid. scan tiles when the whole frame gave nothing or one hit.
  if (results.length < 2) {
    for (final grid in const [(2, 1), (1, 2), (2, 2)]) {
      for (final tile in _tiles(base, grid.$1, grid.$2)) {
        _scanInto(tile, results);
      }
      if (results.length >= 2) break;
    }
  }
  return results.toList();
}

img.Image _fit(img.Image source, int maxSide) {
  final longest = source.width > source.height ? source.width : source.height;
  if (longest < 300) {
    final scale = 300 / longest;
    return img.copyResize(
      source,
      width: (source.width * scale).round(),
      height: (source.height * scale).round(),
    );
  }
  if (longest <= maxSide) return source;
  final scale = maxSide / longest;
  return img.copyResize(
    source,
    width: (source.width * scale).round(),
    height: (source.height * scale).round(),
  );
}

List<img.Image> _tiles(img.Image source, int cols, int rows) {
  final tiles = <img.Image>[];
  final w = source.width ~/ cols;
  final h = source.height ~/ rows;
  // overlap tiles so a code on the seam still appears whole in one of them
  final ox = w ~/ 4;
  final oy = h ~/ 4;
  for (var y = 0; y < rows; y++) {
    for (var x = 0; x < cols; x++) {
      final left = (x * w - ox).clamp(0, source.width - 1);
      final top = (y * h - oy).clamp(0, source.height - 1);
      final right = ((x + 1) * w + ox).clamp(0, source.width);
      final bottom = ((y + 1) * h + oy).clamp(0, source.height);
      if (right - left < 32 || bottom - top < 32) continue;
      tiles.add(
        img.copyCrop(
          source,
          x: left,
          y: top,
          width: right - left,
          height: bottom - top,
        ),
      );
    }
  }
  return tiles;
}

void _scanInto(img.Image image, Set<String> results) {
  if (_scanOnce(image, results)) return;
  // real photos are never pixel sharp. a slight blur matches that reality
  // and averages out speckle noise that otherwise defeats the binarizers.
  if (image.width >= 64 && image.height >= 64) {
    _scanOnce(img.gaussianBlur(image, radius: 1), results);
  }
}

bool _scanOnce(img.Image image, Set<String> results) {
  final before = results.length;
  final pixels = Int32List(image.width * image.height);
  var i = 0;
  for (final pixel in image) {
    final r = pixel.r.toInt();
    final g = pixel.g.toInt();
    final b = pixel.b.toInt();
    pixels[i++] = (0xff << 24) | (r << 16) | (g << 8) | b;
  }
  final source = RGBLuminanceSource(image.width, image.height, pixels);
  final reader = QRCodeReader();
  for (final bitmap in [
    BinaryBitmap(HybridBinarizer(source)),
    BinaryBitmap(GlobalHistogramBinarizer(source)),
    BinaryBitmap(HybridBinarizer(InvertedLuminanceSource(source))),
  ]) {
    try {
      final result = reader.decode(bitmap);
      final text = result.text;
      if (text.isNotEmpty) {
        results.add(text);
        return true;
      }
    } catch (_) {
      // not found or unreadable with this binarizer, try the next
    }
  }
  return results.length > before;
}
