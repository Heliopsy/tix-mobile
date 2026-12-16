// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/platform/qr_scanner.dart';
import 'package:zxing2/qrcode.dart';

/// A camera frame showing [text] as a QR code, [scale] pixels a module,
/// with [padding] spare bytes at the end of every row as camera planes have.
LumaFrame _frame(String text, {int scale = 4, int padding = 0}) {
  final matrix = Encoder.encode(text, ErrorCorrectionLevel.m).matrix!;
  const quiet = 4;
  final size = (matrix.width + 2 * quiet) * scale;
  final stride = size + padding;
  final bytes = Uint8List(stride * size)..fillRange(0, stride * size, 255);
  for (var y = 0; y < matrix.height; y++) {
    for (var x = 0; x < matrix.width; x++) {
      if (matrix.get(x, y) != 1) continue;
      for (var dy = 0; dy < scale; dy++) {
        final row = ((y + quiet) * scale + dy) * stride;
        final from = row + (x + quiet) * scale;
        bytes.fillRange(from, from + scale, 0);
      }
    }
  }
  return LumaFrame(bytes: bytes, stride: stride, width: size, height: size);
}

void main() {
  const link =
      'tix://pair?v=1&server=https%3A%2F%2Ftix.example&tenant=acme&code=K7QX';

  test('reads a QR code from the luminance plane', () {
    expect(decodeQr(_frame(link)), link);
  });

  test('reads rows that carry padding past the picture', () {
    expect(decodeQr(_frame(link, padding: 24)), link);
  });

  test('a frame without a code reads nothing', () {
    final bytes = Uint8List(200 * 200)..fillRange(0, 200 * 200, 128);
    expect(
      decodeQr(LumaFrame(bytes: bytes, stride: 200, width: 200, height: 200)),
      isNull,
    );
  });

  test('desktops have no camera scanner', () {
    expect(const CameraQrScanner().supported, isFalse);
  });

  test('starting on a desktop is refused as unavailable', () async {
    await expectLater(
      const CameraQrScanner().start(),
      throwsA(
        isA<QrScanException>().having(
          (e) => e.failure,
          'failure',
          QrScanFailure.unavailable,
        ),
      ),
    );
  });
}
