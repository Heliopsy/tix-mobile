// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show
        Role,
        SSOExchangeInput,
        SSOProviderOption,
        SignInOptions,
        SignUpInput,
        SignUpOffer,
        SignUpReceipt;

/// One provider a tenant's sign-in screen offers.
typedef SsoProviderOption = SSOProviderOption;

/// The body of `POST /api/v1/auth/sso/exchange`.
typedef SsoExchangeInput = SSOExchangeInput;

/// What a server without `sso.options` offers: passwords and nothing else.
const noSignInOptions = SignInOptions();

/// The name to show for a provider.
extension SsoProviderLabel on SSOProviderOption {
  /// The display name, the key when the server sent none.
  String get label => displayName.isEmpty ? key : displayName;
}

/// Reading what a tenant's sign-in screen offers.
extension SignInChoices on SignInOptions {
  /// Whether the email and password form is offered.
  bool get passwordAllowed => passwordLogin != 'disabled';

  /// The providers an app may sign in with.
  List<SSOProviderOption> get appProviders => appSignIn ? providers : const [];

  /// What sign-up offers here, null unless the server offers it and takes
  /// passwords.
  SignUpOffer? get signUpOffered => passwordAllowed ? signUp : null;
}

/// The input fields of `POST /api/v1/auth/signup` a refusal may name.
const signUpFields = {'email', 'password', 'handle', 'display_name'};

/// The scheme the server redirects a native sign-in to.
const ssoScheme = 'red.tix.mobile';

/// The redirect the app asks the server for.
const ssoRedirect = '$ssoScheme:/sso';

/// How long the code a redirect carries can be exchanged: tix's
/// `SSOHandoffTTL`.
const ssoCodeLifetime = Duration(minutes: 2);

/// The `state` [redirect] carries, null when it carries none or cannot be
/// read.
String? ssoStateOf(Uri redirect) {
  try {
    return redirect.queryParameters['state'];
  } on FormatException {
    return null;
  }
}

/// The S256 challenge of a PKCE [verifier] (RFC 7636, 4.2).
String pkceChallenge(String verifier) =>
    _base64Url(sha256.convert(ascii.encode(verifier)).bytes);

/// [bytes] as unpadded base64url.
String _base64Url(List<int> bytes) =>
    base64Url.encode(bytes).replaceAll('=', '');

/// One provider sign-in under way: where the browser goes and the secrets
/// only this attempt knows.
@immutable
class SsoAttempt {
  /// An attempt at [baseUrl] through [provider].
  const SsoAttempt({
    required this.baseUrl,
    required this.provider,
    required this.verifier,
    required this.state,
  });

  /// Starts an attempt with a 32-byte verifier and a 16-byte state from
  /// [random].
  factory SsoAttempt.start(
    String baseUrl,
    String provider, {
    required Random random,
  }) {
    List<int> bytes(int n) => [for (var i = 0; i < n; i++) random.nextInt(256)];
    return SsoAttempt(
      baseUrl: baseUrl,
      provider: provider,
      verifier: _base64Url(bytes(32)),
      state: _base64Url(bytes(16)),
    );
  }

  /// The server.
  final String baseUrl;

  /// The provider's key.
  final String provider;

  /// The PKCE verifier, sent only to the exchange.
  final String verifier;

  /// The `app_state` the redirect must carry back.
  final String state;

  /// The address to open in the browser.
  Uri get url {
    final base = Uri.parse(baseUrl);
    final prefix = base.path.endsWith('/')
        ? base.path.substring(0, base.path.length - 1)
        : base.path;
    return base.replace(
      path: '$prefix/login/sso/${Uri.encodeComponent(provider)}',
      queryParameters: {
        'app_redirect': ssoRedirect,
        'code_challenge': pkceChallenge(verifier),
        'code_challenge_method': 'S256',
        'app_state': state,
      },
    );
  }
}
