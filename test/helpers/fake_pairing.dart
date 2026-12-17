// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:dio/dio.dart';

import 'fake_tix.dart';

/// A pairing code the fake server knows: a token pairing when [email] is
/// null, else a sign-in pairing for that account, asking for a second
/// factor code when [code] is set.
class FakePairingCode {
  FakePairingCode({
    required this.tenant,
    this.email,
    this.code = false,
    this.expired = false,
  });

  final String tenant;
  final String? email;
  final bool code;
  final bool expired;
  bool used = false;
}

/// tix's QR pairing on a [FakeTix]: `POST /api/v1/auth/pair` trades a
/// one-time code, in the tenant `X-Tix-Tenant` names, for a new API token,
/// a session, or a second factor challenge.
class FakePairing {
  FakePairing._(this.server);

  /// Adds the route to [server].
  factory FakePairing.on(FakeTix server) {
    final p = FakePairing._(server);
    server.publicRoutes.add(p._public);
    return p;
  }

  final FakeTix server;

  /// Live codes by value.
  final codes = <String, FakePairingCode>{};

  /// Answers every redeem with 429, as tix's sign-in throttle does.
  bool throttled = false;

  /// Answers 404 with no route, as a tix without pairing does.
  bool missing = false;

  /// The tokens minted, in order.
  final minted = <String>[];

  /// The tenant each redemption named, in order.
  final tenants = <String?>[];

  FakeResponse? _public(RequestOptions o, String path) {
    if (path != '/api/v1/auth/pair' || o.method != 'POST') return null;
    if (missing) {
      return FakeResponse(404, envelope('not_found', 'no such route'));
    }
    if (throttled) {
      return FakeResponse(
        429,
        envelope(
          'precondition_failed',
          'too many sign-in attempts from this address; try again in 30 '
              'seconds',
        ),
      );
    }
    final tenant = o.headers['X-Tix-Tenant'] as String?;
    tenants.add(tenant);
    final body = o.data as Map<String, dynamic>;
    final code = codes[body['code']];
    if (code == null || code.tenant != tenant || code.used || code.expired) {
      return FakeResponse(
        401,
        envelope('unauthenticated', 'invalid credentials'),
      );
    }
    code.used = true;
    final email = code.email;
    if (email == null) {
      final token = 'paired-${minted.length + 1}';
      minted.add(token);
      server.tokens[token] = code.tenant;
      return FakeResponse(200, {
        'kind': 'token',
        'tenant_key': code.tenant,
        'token': {'token': token, 'name': 'phone'},
      });
    }
    if (code.code) {
      return FakeResponse(200, {
        'kind': 'sign_in',
        'tenant_key': code.tenant,
        'challenge': {'kind': 'code', 'ticket': server.issueTicket(email)},
      });
    }
    return FakeResponse(200, {
      'kind': 'sign_in',
      'tenant_key': code.tenant,
      ...server.signedIn(email, code.tenant),
    });
  }
}
