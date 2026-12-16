// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'pairing_flow.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Connecting with a pairing link, one step at a time. A link [initial],
/// from a `tix://` link or a share, is read straight away; nothing is sent
/// before [confirm].

@ProviderFor(PairingFlow)
final pairingFlowProvider = PairingFlowFamily._();

/// Connecting with a pairing link, one step at a time. A link [initial],
/// from a `tix://` link or a share, is read straight away; nothing is sent
/// before [confirm].
final class PairingFlowProvider
    extends $NotifierProvider<PairingFlow, PairStep> {
  /// Connecting with a pairing link, one step at a time. A link [initial],
  /// from a `tix://` link or a share, is read straight away; nothing is sent
  /// before [confirm].
  PairingFlowProvider._({
    required PairingFlowFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'pairingFlowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pairingFlowHash();

  @override
  String toString() {
    return r'pairingFlowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PairingFlow create() => PairingFlow();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PairStep value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PairStep>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PairingFlowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pairingFlowHash() => r'5e66f88d93c1c4427db879cba440d5337262df95';

/// Connecting with a pairing link, one step at a time. A link [initial],
/// from a `tix://` link or a share, is read straight away; nothing is sent
/// before [confirm].

final class PairingFlowFamily extends $Family
    with
        $ClassFamilyOverride<
          PairingFlow,
          PairStep,
          PairStep,
          PairStep,
          String
        > {
  PairingFlowFamily._()
    : super(
        retry: null,
        name: r'pairingFlowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Connecting with a pairing link, one step at a time. A link [initial],
  /// from a `tix://` link or a share, is read straight away; nothing is sent
  /// before [confirm].

  PairingFlowProvider call(String initial) =>
      PairingFlowProvider._(argument: initial, from: this);

  @override
  String toString() => r'pairingFlowProvider';
}

/// Connecting with a pairing link, one step at a time. A link [initial],
/// from a `tix://` link or a share, is read straight away; nothing is sent
/// before [confirm].

abstract class _$PairingFlow extends $Notifier<PairStep> {
  late final _$args = ref.$arg as String;
  String get initial => _$args;

  PairStep build(String initial);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<PairStep, PairStep>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PairStep, PairStep>,
              PairStep,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
