// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A real 48 by 48 PNG, small enough to inline.
final Uint8List pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAADAAAAAwCAIAAADYYG7QAAABYklEQVR42u3OTUsCURTG8eeT'
  'tA5atGjRomjRokWLiKBFUoGEUDFYYsiQSYa9SCIDJkn2LmKYMCBBBBFEEPiZWrUYCBE8c+ee'
  'G5zFhd/y8Jw/RmM9UTC2+i0Kxte/RMFE/FMUTG58iIKpxLsomNl8EwWz26+iYM55MeinNz2M'
  '4gLmd7qmEDUBlREspHwjQmsCoTtYSnf4FGsC9BSWM22mSDUBYg0rbotJI4hYw9p+k0kjiFhD'
  'PPfIpBFErCFxeM+kEUSsYevohkkjiFiDc1xn0ggi1rB7WmPSCCLWsFesMmkEEWtwSxW+SDX0'
  'FA7KnhGKNaE7yHtlU0JrVEZQqJwbRNQoLuCsWhQFpcsTUeBdFUTBxXVeFNRuc6Kg/pAVBXcN'
  'VxQ0mhkjRpKLBPUdtJ7SHHTHAJVBPLdTeiKl9KNn8Xfnd5KKtFP6DRvHwF3XdwhGUuiP+I8f'
  'HDbIBtkgG2SDpAf9AtUoi8tWvUl4AAAAAElFTkSuQmCC',
);

/// Bytes that are no image at all.
final Uint8List notAnImage = Uint8List.fromList(utf8.encode('not a picture'));

/// Decodes every image on screen outside the fake async zone, where the
/// engine's codec runs, then settles.
Future<void> settleImages(WidgetTester tester) async {
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    for (final e in find.byType(Image).evaluate()) {
      await precacheImage((e.widget as Image).image, e, onError: (_, _) {});
    }
  });
  await tester.pumpAndSettle();
}

/// Whether [avatar] draws a decoded picture rather than its monogram.
bool drawsPicture(WidgetTester tester, Finder avatar) {
  final raw = find.descendant(of: avatar, matching: find.byType(RawImage));
  return raw.evaluate().isNotEmpty &&
      tester.widget<RawImage>(raw.first).image != null;
}
