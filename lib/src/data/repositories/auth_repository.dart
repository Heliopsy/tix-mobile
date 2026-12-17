// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math';

import 'package:tix_mobile/src/core/capability/server_features.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show IssuedToken, PairingResult, RedeemPairingInput, RotateTokenInput;
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/auth.dart';
import 'package:tix_mobile/src/data/models/invite_link.dart';
import 'package:tix_mobile/src/data/models/pairing_link.dart';
import 'package:tix_mobile/src/data/models/sso.dart';

/// Checking servers, signing in and switching tenant.
class AuthRepository {
  /// Builds clients with [_build]; PKCE verifiers and states come from
  /// [random], a secure one unless a test gives its own.
  AuthRepository(this._build, {Random? random})
    : _random = random ?? Random.secure();

  final TixApiFactory _build;
  final Random _random;

  /// The surface sessions are minted for: tix's session policy and the
  /// tenant's second factor rule for the command line fit an app best.
  static const Surface _surface = Surface.cli;

  /// The server root for [input], once `GET /healthz` answers like tix.
  Future<String> checkServer(String input) async {
    final baseUrl = normalizeServerUrl(input);
    if (baseUrl == null) throw const TixException(TixErrorKind.badUrl);
    try {
      await _build(baseUrl, null).server.health();
    } on TixException catch (e) {
      if (e.kind == TixErrorKind.notFound) {
        throw TixException(TixErrorKind.notTix, status: e.status);
      }
      rethrow;
    }
    return baseUrl;
  }

  /// The tix version the server at [baseUrl] runs, from `GET /healthz`.
  Future<String> serverVersion(String baseUrl) async =>
      (await _build(baseUrl, null).server.health()).version;

  /// Who [credential] is at [baseUrl], with the tenant's key and name.
  ///
  /// tix names the tenant in `whoami` for a person's session only; an API
  /// token answers as an agent with the tenant's id alone. The key and name
  /// are then read from `GET /tenants/{id}`, which a token with
  /// `tenant:admin` (or `*`) may read; any other token stays unnamed.
  Future<Actor> whoami(String baseUrl, Credential credential) async {
    final api = _build(baseUrl, credential);
    final me = await api.identity.whoami();
    if (me.tenantKey.isNotEmpty || me.tenantId.isEmpty) return me;
    try {
      final t = await api.tenant.show(me.tenantId);
      return me.copyWith(
        tenantKey: t.key,
        tenantName: t.name,
        tenantIcon: me.tenantIcon.isEmpty ? t.icon : me.tenantIcon,
        tenantIconName: me.tenantIconName.isEmpty
            ? t.iconName
            : me.tenantIconName,
        tenantIconImage: me.tenantIconImage.isEmpty
            ? t.iconImage
            : me.tenantIconImage,
      );
    } on TixException catch (e) {
      if (e.kind != TixErrorKind.forbidden && e.kind != TixErrorKind.notFound) {
        rethrow;
      }
      return me;
    }
  }

  /// How long a sign-in at [baseUrl] lasts and whether "keep me signed in"
  /// is offered (`session.policy`), or null from a tix that predates it.
  ///
  /// A tix older than v0.58.0 has no such route, and answers a request for
  /// it without a credential as unauthenticated rather than not found.
  Future<SessionPolicy?> sessionPolicy(String baseUrl) async {
    try {
      return await _build(baseUrl, null).session.policy();
    } on TixException catch (e) {
      if (e.kind == TixErrorKind.notFound ||
          e.kind == TixErrorKind.unauthenticated) {
        return null;
      }
      rethrow;
    }
  }

  /// The first step of a sign-in, asking for a remembered session when
  /// [remember] and this step completes it. [newPassword] answers a
  /// `password_change` challenge; tix judges it.
  Future<LoginResult> login(
    String baseUrl, {
    required String email,
    required String password,
    String? newPassword,
    String? tenant,
    bool remember = false,
  }) async {
    final address = email.trim();
    if (address.isEmpty) throw const TixException(TixErrorKind.emailRequired);
    if (password.isEmpty) {
      throw const TixException(TixErrorKind.passwordRequired);
    }
    if (newPassword != null && newPassword.isEmpty) {
      throw const TixException(TixErrorKind.newPasswordRequired);
    }
    return await _complete(
      _build(baseUrl, null, tenant: tenant).session.login(
        LoginRequest(
          email: address,
          password: password,
          newPassword: newPassword,
          surface: _surface,
          remember: remember ? true : null,
        ),
      ),
    );
  }

  /// The second step of a sign-in: [code] for the challenge [ticket],
  /// asking for a remembered session when [remember].
  Future<LoginResult> loginCode(
    String baseUrl, {
    required String ticket,
    required String code,
    bool remember = false,
  }) async {
    final value = code.trim();
    if (value.isEmpty) throw const TixException(TixErrorKind.codeRequired);
    return await _complete(
      _build(baseUrl, null).session.login(
        LoginRequest(
          ticket: ticket,
          code: value,
          surface: _surface,
          remember: remember ? true : null,
        ),
      ),
    );
  }

  /// A session in [tenant] for the session [session], which tix ends.
  Future<LoginResult> switchTenant(
    String baseUrl, {
    required String session,
    required String tenant,
    String? code,
  }) => _complete(
    _build(baseUrl, SessionCredential(session)).session.switchTenant(
      SwitchTenantInput(tenant: tenant, code: code?.trim(), surface: _surface),
    ),
    signingIn: false,
  );

  /// Rotates the API token [credential] presents at [baseUrl]: a new one of
  /// the same name, scopes and lifetime, whose value is in the answer and
  /// nowhere else (`token.rotate`). The old one keeps working for [grace],
  /// so requests already sent with it still land.
  Future<IssuedToken> rotateToken(
    String baseUrl,
    BearerCredential credential, {
    String grace = '1m',
  }) async {
    final api = _build(baseUrl, credential);
    final me = await api.identity.whoami();
    if (me.tokenId.isEmpty) {
      throw const TixException(TixErrorKind.tokenRequired);
    }
    return await api.token.rotate(
      me.tokenId,
      body: RotateTokenInput(grace: grace),
    );
  }

  /// What the invite [link] admits to, read without a credential
  /// (`invite.preview`). Never cached: the link is a secret.
  Future<InvitePreview> previewInvite(InviteLink link) =>
      _build(link.baseUrl, null).invite.preview(link.token);

  /// Accepts the invite [link] with [password], the new one or an existing
  /// account's own, and signs in as a sign-in does (`invite.accept`).
  Future<LoginResult> acceptInvite(
    InviteLink link, {
    required String password,
    String displayName = '',
    String code = '',
  }) async {
    if (password.isEmpty) {
      throw const TixException(TixErrorKind.passwordRequired);
    }
    return await _complete(
      _build(link.baseUrl, null).invite.accept(
        link.token,
        AcceptInviteInput(
          password: password,
          displayName: displayName.trim().isEmpty ? null : displayName.trim(),
          code: code.trim().isEmpty ? null : code.trim(),
          surface: _surface,
        ),
      ),
    );
  }

  /// Redeems the one-time code of [link] without a credential, in its
  /// tenant (`pairing.redeem`). A refused code is
  /// [TixErrorKind.pairingRefused], too many attempts
  /// [TixErrorKind.rateLimited], and a tix without the route
  /// [TixErrorKind.pairingUnsupported], each keeping the server's words. A
  /// tix older than [pairingSince] is [TixErrorKind.pairingUnsupported]
  /// before the code is sent. A sign-in pairing's challenge is checked as a
  /// sign-in's is.
  Future<PairingResult> redeemPairing(PairingLink link) async {
    if (!supportsPairing(await serverVersion(link.baseUrl))) {
      throw const TixException(TixErrorKind.pairingUnsupported);
    }
    final PairingResult result;
    try {
      result = await _build(
        link.baseUrl,
        null,
        tenant: link.tenant,
      ).pairing.redeem(RedeemPairingInput(code: link.code));
    } on TixException catch (e) {
      final kind = switch (e) {
        TixException(details: {'reason': 'second_factor_required'}) =>
          TixErrorKind.secondFactorSetup,
        TixException(status: 429) => TixErrorKind.rateLimited,
        TixException(missingRoute: true) => TixErrorKind.pairingUnsupported,
        TixException(
          kind: TixErrorKind.unauthenticated ||
              TixErrorKind.notFound ||
              TixErrorKind.forbidden ||
              TixErrorKind.invalid,
        ) =>
          TixErrorKind.pairingRefused,
        _ => null,
      };
      if (kind == null) rethrow;
      throw TixException(
        kind,
        message: e.message,
        status: e.status,
        requestId: e.requestId,
        details: e.details,
      );
    }
    if (result.mintedToken.isNotEmpty) return result;
    await _complete(Future.syncValue(result.signIn));
    return result;
  }

  /// What the sign-in screen at [baseUrl] offers (`sso.options`), or
  /// [noSignInOptions] from a tix without the route, which answers it
  /// without a credential as unauthenticated or not found.
  Future<SignInOptions> signInOptions(String baseUrl) async {
    try {
      return await _build(baseUrl, null).sso.options();
    } on TixException catch (e) {
      if (e.kind == TixErrorKind.notFound ||
          e.kind == TixErrorKind.unauthenticated) {
        return noSignInOptions;
      }
      rethrow;
    }
  }

  /// Creates an account at [baseUrl] (`session.signup`). tix signs no one
  /// in and answers the same whether the address was free.
  ///
  /// A refusal naming a field is left as it is, for the form to show under
  /// that field; any other failure becomes [TixErrorKind.signUpFailed]
  /// carrying it.
  Future<SignUpReceipt> signUp(
    String baseUrl, {
    required String email,
    required String password,
    String handle = '',
    String displayName = '',
  }) async {
    final address = email.trim();
    if (address.isEmpty) throw const TixException(TixErrorKind.emailRequired);
    if (password.isEmpty) {
      throw const TixException(TixErrorKind.passwordRequired);
    }
    try {
      return await _build(baseUrl, null).session.signup(
        SignUpInput(
          email: address,
          password: password,
          handle: handle.trim().isEmpty ? null : handle.trim(),
          displayName: displayName.trim().isEmpty ? null : displayName.trim(),
        ),
      );
    } on TixException catch (e) {
      final field = e.details['field'];
      if (e.kind == TixErrorKind.invalid && field is String && field != '') {
        rethrow;
      }
      throw TixException(
        TixErrorKind.signUpFailed,
        message: e.message,
        status: e.status,
        requestId: e.requestId,
        details: e.details,
        cause: e,
      );
    }
  }

  /// A new sign-in at [baseUrl] through the provider [provider], with its
  /// own PKCE verifier and state.
  SsoAttempt startSso(String baseUrl, String provider) =>
      SsoAttempt.start(baseUrl, provider, random: _random);

  /// Finishes [attempt] with the [redirect] the browser came back with:
  /// checks its state, reads its code and exchanges it with the verifier.
  Future<LoginResult> finishSso(SsoAttempt attempt, Uri redirect) async {
    if (redirect.scheme.toLowerCase() != ssoScheme ||
        ssoStateOf(redirect) != attempt.state) {
      throw const TixException(TixErrorKind.ssoStateMismatch);
    }
    final q = redirect.queryParameters;
    final error = q['error'] ?? '';
    final code = q['code'] ?? '';
    switch (error) {
      case 'access_denied':
        throw const TixException(TixErrorKind.ssoDenied);
      case 'not_linked':
        throw const TixException(TixErrorKind.ssoNotLinked);
      case 'expired':
        throw const TixException(TixErrorKind.ssoExpired);
    }
    if (error.isNotEmpty || code.isEmpty) {
      throw TixException(
        TixErrorKind.ssoFailed,
        details: {if (error.isNotEmpty) 'reason': error},
      );
    }
    final LoginResult result;
    try {
      result = await _build(attempt.baseUrl, null).sso.exchange(
        SsoExchangeInput(code: code, codeVerifier: attempt.verifier),
      );
    } on TixException catch (e) {
      if (e.kind != TixErrorKind.unauthenticated) rethrow;
      throw TixException(
        TixErrorKind.ssoRejected,
        message: e.message,
        status: e.status,
        requestId: e.requestId,
      );
    }
    return await _complete(Future.syncValue(result));
  }

  /// Ends [session] on the server.
  Future<void> logout(String baseUrl, String session) =>
      _build(baseUrl, SessionCredential(session)).session.logout();

  Future<LoginResult> _complete(
    Future<LoginResult> call, {
    bool signingIn = true,
  }) async {
    final LoginResult result;
    try {
      result = await call;
    } on TixException catch (e) {
      if (e.details['reason'] == 'second_factor_required') {
        throw const TixException(TixErrorKind.secondFactorSetup);
      }
      if (signingIn && e.kind == TixErrorKind.unauthenticated) {
        throw TixException(
          TixErrorKind.badCredentials,
          message: e.message,
          status: e.status,
          requestId: e.requestId,
        );
      }
      rethrow;
    }
    final challenge = result.challenge;
    if (challenge == null) return result;
    return switch (challenge.kind) {
      TOTPChallengeKind.code => result,
      TOTPChallengeKind.enrol when signingIn && challenge.enrolment != null =>
        result,
      TOTPChallengeKind.passwordChange when signingIn => result,
      _ => throw const TixException(TixErrorKind.secondFactorSetup),
    };
  }
}
