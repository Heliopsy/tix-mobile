// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/platform/deep_links.dart';
import 'package:tix_mobile/src/core/router/routes.dart';

/// Opens the pairing screen for every pairing link the platform hands over,
/// signed in or not. A link that arrives before the saved session has
/// loaded waits for it, since until then every route leads to the splash.
class PairingLinks {
  /// Follows the intake's pairing links on the router once the session
  /// settles.
  PairingLinks(this._intake, this._router, this._session) {
    _links = _intake.pairings.listen(_show);
    _session.addListener(_settled);
    final held = _intake.takePairing();
    if (held != null) _show(held);
  }

  final DeepLinkIntake _intake;
  final GoRouter _router;
  final ValueListenable<AsyncValue<Object?>> _session;
  late final StreamSubscription<Uri> _links;
  Uri? _waiting;

  bool get _loading => _session.value.isLoading && !_session.value.hasValue;

  void _show(Uri link) {
    if (_loading) {
      _waiting = link;
      return;
    }
    unawaited(_router.push(Routes.pair, extra: link.toString()));
  }

  void _settled() {
    final waiting = _waiting;
    if (waiting == null || _loading) return;
    _waiting = null;
    scheduleMicrotask(() => _show(waiting));
  }

  /// Stops following.
  void dispose() {
    _session.removeListener(_settled);
    unawaited(_links.cancel());
  }
}
