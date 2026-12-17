// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/data/models/pairing_link.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart';

export 'package:tix_mobile/src/data/models/pairing_link.dart' show PairingLink;

part 'pairing_flow.g.dart';

/// Where connecting with a QR code has got to.
@immutable
sealed class PairStep {
  const PairStep();
}

/// Waiting for a QR code to be scanned or a link pasted.
final class PairScan extends PairStep {
  /// Scanning.
  const PairScan();
}

/// A link was read; the person confirms its server and tenant.
final class PairConfirm extends PairStep {
  /// Asks about [link].
  const PairConfirm(this.link);

  /// The link read.
  final PairingLink link;
}

/// The code is being redeemed.
final class PairRedeeming extends PairStep {
  /// Redeeming [link].
  const PairRedeeming(this.link);

  /// The link being redeemed.
  final PairingLink link;
}

/// The link could not be read or the server refused it.
final class PairFailed extends PairStep {
  /// Failed with [error].
  const PairFailed(this.error);

  /// What went wrong, a [Exception] the error state explains.
  final Object error;
}

/// Redeemed a sign-in pairing that asks for more, such as a second factor
/// code: it goes on in the connect flow [pairingFlowKey].
final class PairSignIn extends PairStep {
  /// Goes on signing in.
  const PairSignIn();
}

/// Paired: the new context is saved and active.
final class PairDone extends PairStep {
  /// Done.
  const PairDone();
}

/// Connecting with a pairing link, one step at a time. A link [initial],
/// from a `tix://` link or a share, is read straight away; nothing is sent
/// before [confirm].
@riverpod
class PairingFlow extends _$PairingFlow {
  @override
  PairStep build(String initial) =>
      initial.isEmpty ? const PairScan() : _read(initial);

  PairStep _read(String text) {
    try {
      return PairConfirm(PairingLink.read(text));
    } on Exception catch (e) {
      return PairFailed(e);
    }
  }

  /// Reads [text], a scanned or pasted pairing link, and asks to confirm it.
  void read(String text) {
    if (state is PairScan || state is PairFailed) state = _read(text);
  }

  /// Redeems the confirmed link's code in the connect flow
  /// [pairingFlowKey], which saves what it gives. A sign-in that asks for
  /// more keeps that flow alive for the connect screen to go on with.
  Future<void> confirm() async {
    final step = state;
    if (step is! PairConfirm) return;
    state = PairRedeeming(step.link);
    final flow = connectFlowProvider(pairingFlowKey);
    final keep = ref.listen(flow, (_, _) {});
    try {
      await ref.read(flow.notifier).pair(step.link);
    } on Exception catch (e) {
      keep.close();
      if (ref.mounted) state = PairFailed(e);
      return;
    }
    if (ref.read(flow) is ConnectDone) {
      keep.close();
      if (ref.mounted) state = const PairDone();
      return;
    }
    ref.onDispose(keep.close);
    if (ref.mounted) state = const PairSignIn();
  }

  /// Back to scanning, forgetting the link.
  void restart() => state = const PairScan();
}
