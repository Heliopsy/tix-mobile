// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:typed_data';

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
