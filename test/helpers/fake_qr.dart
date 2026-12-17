// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:tix_mobile/src/core/platform/qr_scanner.dart';

/// A [QrScanner] without a camera: [failure] makes [start] refuse, and
/// [show] hands a code to the open scan.
class FakeQrScanner implements QrScanner {
  FakeQrScanner({this.supported = true, this.failure});

  @override
  final bool supported;

  /// Why [start] fails, null to open.
  QrScanFailure? failure;

  /// How many times the camera was opened and closed.
  int starts = 0;
  int stops = 0;

  FakeQrScan? _open;

  /// The scan open now, if any.
  FakeQrScan? get open => _open;

  @override
  Future<QrScan> start() async {
    starts++;
    final why = failure;
    if (why != null) throw QrScanException(why);
    return _open = FakeQrScan(this);
  }

  /// The camera reads [text].
  void show(String text) => _open!._codes.add(text);
}

/// The scan a [FakeQrScanner] opened.
class FakeQrScan implements QrScan {
  FakeQrScan(this._scanner);

  final FakeQrScanner _scanner;
  final _codes = StreamController<String>.broadcast();

  @override
  Stream<String> get codes => _codes.stream;

  @override
  Widget preview() => const SizedBox(key: Key('fake.camera'));

  @override
  Future<void> stop() async {
    _scanner
      ..stops += 1
      .._open = null;
    await _codes.close();
  }
}
