// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zxing2/qrcode.dart';

part 'qr_scanner.g.dart';

/// Why the camera could not scan.
enum QrScanFailure {
  /// The person, or a policy, refused the camera permission.
  permissionDenied,

  /// There is no camera, or it would not open.
  unavailable,
}

/// The camera could not be started for [failure].
class QrScanException implements Exception {
  /// Fails for [failure].
  const QrScanException(this.failure);

  /// Why.
  final QrScanFailure failure;

  @override
  String toString() => 'QrScanException(${failure.name})';
}

/// Reading QR codes with the camera, behind an interface so tests need no
/// camera.
abstract interface class QrScanner {
  /// Whether this platform scans with a camera at all.
  bool get supported;

  /// Opens the camera; throws [QrScanException] when it cannot.
  Future<QrScan> start();
}

/// An open camera reading QR codes.
abstract interface class QrScan {
  /// The text of every QR code read, as it is read.
  Stream<String> get codes;

  /// The camera's picture. Platform glue rather than a screen: it is the
  /// texture the camera draws into.
  Widget preview();

  /// Closes the camera.
  Future<void> stop();
}

/// [QrScanner] with the `camera` plugin and zxing2, on Android and iOS.
class CameraQrScanner implements QrScanner {
  /// Creates the service.
  const CameraQrScanner();

  @override
  bool get supported => Platform.isAndroid || Platform.isIOS;

  @override
  Future<QrScan> start() async {
    if (!supported) throw const QrScanException(QrScanFailure.unavailable);
    final CameraController controller;
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw const QrScanException(QrScanFailure.unavailable);
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );
      controller = CameraController(
        camera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await controller.initialize();
    } on CameraException catch (e) {
      throw QrScanException(
        e.code.startsWith('CameraAccess')
            ? QrScanFailure.permissionDenied
            : QrScanFailure.unavailable,
      );
    }
    final scan = _CameraQrScan(controller);
    await scan._listen();
    return scan;
  }
}

class _CameraQrScan implements QrScan {
  _CameraQrScan(this._controller);

  final CameraController _controller;
  final _codes = StreamController<String>.broadcast();
  bool _decoding = false;
  bool _stopped = false;

  @override
  Stream<String> get codes => _codes.stream;

  Future<void> _listen() => _controller.startImageStream((image) {
    if (_decoding || _stopped || image.planes.isEmpty) return;
    _decoding = true;
    final luma = image.planes.first;
    final frame = LumaFrame(
      bytes: Uint8List.fromList(luma.bytes),
      stride: luma.bytesPerRow,
      width: image.width,
      height: image.height,
    );
    unawaited(
      Isolate.run(_decodeLater(frame))
          .then((text) {
            if (text != null && !_stopped) _codes.add(text);
          })
          .whenComplete(() => _decoding = false),
    );
  });

  @override
  Widget preview() => CameraPreview(_controller);

  @override
  Future<void> stop() async {
    if (_stopped) return;
    _stopped = true;
    if (_controller.value.isStreamingImages) {
      await _controller.stopImageStream();
    }
    await _controller.dispose();
    await _codes.close();
  }
}

/// One frame's luminance: [height] rows of [width] bytes, each row starting
/// [stride] bytes after the one before.
@immutable
class LumaFrame {
  /// A frame of [bytes].
  const LumaFrame({
    required this.bytes,
    required this.stride,
    required this.width,
    required this.height,
  });

  /// The luminance plane.
  final Uint8List bytes;

  /// Bytes from one row to the next, at least [width].
  final int stride;

  /// Pixels in a row.
  final int width;

  /// Rows.
  final int height;
}

/// A closure over [frame] alone, so the isolate receives nothing else.
String? Function() _decodeLater(LumaFrame frame) =>
    () => decodeQr(frame);

/// The text of the QR code in [frame], or null when none can be read.
String? decodeQr(LumaFrame frame) {
  try {
    final bitmap = BinaryBitmap(HybridBinarizer(_LumaSource(frame)));
    return QRCodeReader().decode(bitmap).text;
  } on ReaderException {
    return null;
  }
}

class _LumaSource extends LuminanceSource {
  _LumaSource(this._frame) : super(_frame.width, _frame.height);

  final LumaFrame _frame;

  @override
  Int8List getRow(int y, Int8List? row) {
    final out = row != null && row.length >= width ? row : Int8List(width);
    final start = y * _frame.stride;
    out.setRange(0, width, Int8List.sublistView(_frame.bytes, start));
    return out;
  }

  @override
  Int8List getMatrix() {
    final out = Int8List(width * height);
    for (var y = 0; y < height; y++) {
      out.setRange(
        y * width,
        (y + 1) * width,
        Int8List.sublistView(_frame.bytes, y * _frame.stride),
      );
    }
    return out;
  }
}

/// The platform's QR scanner.
@Riverpod(keepAlive: true)
QrScanner qrScanner(Ref ref) => const CameraQrScanner();
