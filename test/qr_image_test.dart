import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:sigilbox/import/importers.dart';
import 'package:sigilbox/import/qr_image.dart';
import 'package:zxing2/qrcode.dart';

// renders a qr with the zxing2 encoder into a png, the same library the
// decoder uses, so a failure means a real decode problem rather than a
// format mismatch.
Uint8List renderQrPng(
  String content, {
  int module = 6,
  int quiet = 4,
  int rotate = 0,
  bool noise = false,
  int seed = 7,
}) {
  final code = Encoder.encode(content, ErrorCorrectionLevel.m);
  final matrix = code.matrix!;
  final size = (matrix.width + quiet * 2) * module;
  final image = img.Image(width: size, height: size);
  img.fill(image, color: img.ColorRgb8(255, 255, 255));
  for (var y = 0; y < matrix.height; y++) {
    for (var x = 0; x < matrix.width; x++) {
      if (matrix.get(x, y) == 0) continue;
      img.fillRect(
        image,
        x1: (x + quiet) * module,
        y1: (y + quiet) * module,
        x2: (x + quiet + 1) * module,
        y2: (y + quiet + 1) * module,
        color: img.ColorRgb8(0, 0, 0),
      );
    }
  }
  var out = image;
  if (noise) {
    final rng = Random(seed);
    for (var i = 0; i < size * size ~/ 40; i++) {
      final x = rng.nextInt(size);
      final y = rng.nextInt(size);
      final gray = 100 + rng.nextInt(120);
      image.setPixelRgb(x, y, gray, gray, gray);
    }
  }
  if (rotate != 0) out = img.copyRotate(out, angle: rotate);
  return Uint8List.fromList(img.encodePng(out));
}

const link1 =
    'otpauth://totp/Example:alice@example.com?secret=JBSWY3DPEHPK3PXP&issuer=Example';
const link2 =
    'otpauth://totp/Other:bob@example.com?secret=GEZDGNBVGY3TQOJQ&issuer=Other';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('decodes a plain qr png', () async {
    final png = renderQrPng(link1);
    final strings = await decodeQrStrings(png);
    expect(strings, contains(link1));
  });

  test('decodes a small qr', () async {
    final png = renderQrPng(link1, module: 3);
    final strings = await decodeQrStrings(png);
    expect(strings, contains(link1));
  });

  test('decodes a rotated qr with noise', () async {
    final png = renderQrPng(link1, rotate: 90, noise: true, module: 8);
    final strings = await decodeQrStrings(png);
    expect(strings, contains(link1));
  });

  test('decodes a large photo-like image', () async {
    // qr pasted onto a big noisy background, like a phone photo
    final qr = renderQrPng(link1, module: 6);
    final qrImage = img.decodePng(qr)!;
    final photo = img.Image(width: 2000, height: 1500);
    final rng = Random(3);
    for (final pixel in photo) {
      final gray = 150 + rng.nextInt(60);
      pixel
        ..r = gray
        ..g = gray
        ..b = gray;
    }
    img.compositeImage(photo, qrImage, dstX: 600, dstY: 450);
    final bytes = Uint8List.fromList(img.encodeJpg(photo, quality: 85));
    final strings = await decodeQrStrings(bytes);
    expect(strings, contains(link1));
  });

  test('decodes two codes in one image', () async {
    final a = img.decodePng(renderQrPng(link1, module: 4))!;
    final b = img.decodePng(renderQrPng(link2, module: 4))!;
    final both = img.Image(
      width: a.width + b.width + 60,
      height: a.height + 40,
    );
    img.fill(both, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(both, a, dstX: 20, dstY: 20);
    img.compositeImage(both, b, dstX: a.width + 40, dstY: 20);
    final bytes = Uint8List.fromList(img.encodePng(both));
    final strings = await decodeQrStrings(bytes);
    expect(strings, containsAll([link1, link2]));
  });

  test('an image without a qr returns nothing', () async {
    final image = img.Image(width: 300, height: 300);
    img.fill(image, color: img.ColorRgb8(120, 130, 140));
    final bytes = Uint8List.fromList(img.encodePng(image));
    expect(await decodeQrStrings(bytes), isEmpty);
  });

  test('corrupt image bytes return nothing and never throw', () async {
    final garbage = Uint8List.fromList([
      0x89,
      0x50,
      ...List.generate(200, (i) => i % 256),
    ]);
    expect(await decodeQrStrings(garbage), isEmpty);
  });

  test('parseImport routes a qr image to accounts', () async {
    final batch = await parseImport(renderQrPng(link1));
    expect(batch.accounts, hasLength(1));
    expect(batch.accounts.first.name, 'alice@example.com');
  });

  test('parseImport reports images with no qr plainly', () async {
    final image = img.Image(width: 200, height: 200);
    img.fill(image, color: img.ColorRgb8(255, 255, 255));
    final bytes = Uint8List.fromList(img.encodePng(image));
    await expectLater(
      () => parseImport(bytes),
      throwsA(
        predicate(
          (e) => e.toString().contains('No QR code was found in that image'),
        ),
      ),
    );
  });

  test('parseImport rejects qr images that are not account links', () async {
    final bytes = renderQrPng('https://example.com/not-an-account');
    await expectLater(
      () => parseImport(bytes),
      throwsA(
        predicate(
          (e) => e.toString().contains('That QR code is not an account link'),
        ),
      ),
    );
  });

  test('jpeg, gif and bmp magic are detected', () {
    expect(
      looksLikeImage(Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0])),
      isTrue,
    );
    expect(
      looksLikeImage(Uint8List.fromList([0x47, 0x49, 0x46, 0x38])),
      isTrue,
    );
    expect(looksLikeImage(Uint8List.fromList([0x42, 0x4d, 0, 0])), isTrue);
    expect(
      looksLikeImage(
        Uint8List.fromList([
          0x52,
          0x49,
          0x46,
          0x46,
          0,
          0,
          0,
          0,
          0x57,
          0x45,
          0x42,
          0x50,
        ]),
      ),
      isTrue,
    );
    expect(
      looksLikeImage(Uint8List.fromList([0x7b, 0x22, 0x61, 0x22])),
      isFalse,
    );
  });

  test('a gif encoded qr decodes', () async {
    final png = renderQrPng(link1);
    final decoded = img.decodePng(png)!;
    final gif = Uint8List.fromList(img.encodeGif(decoded));
    final strings = await decodeQrStrings(gif);
    expect(strings, contains(link1));
  });
}
