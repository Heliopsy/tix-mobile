// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'qr_scanner.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The platform's QR scanner.

@ProviderFor(qrScanner)
final qrScannerProvider = QrScannerProvider._();

/// The platform's QR scanner.

final class QrScannerProvider
    extends $FunctionalProvider<QrScanner, QrScanner, QrScanner>
    with $Provider<QrScanner> {
  /// The platform's QR scanner.
  QrScannerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'qrScannerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$qrScannerHash();

  @$internal
  @override
  $ProviderElement<QrScanner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  QrScanner create(Ref ref) {
    return qrScanner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(QrScanner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<QrScanner>(value),
    );
  }
}

String _$qrScannerHash() => r'157a2d20666a18706ca87d213da7b060ea798827';
