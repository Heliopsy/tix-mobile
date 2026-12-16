// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show IssuedToken, LoginResult;

/// The scheme of a pairing link.
const pairingScheme = 'tix';

/// The host of a pairing link, `tix://pair`.
const pairingHost = 'pair';

/// The pairing link format this app reads.
const pairingVersion = 1;

final _word = RegExp(r'^\S+$');

/// Whether [uri] is meant as a pairing link, whatever its version or shape.
bool isPairingLink(Uri uri) =>
    uri.scheme.toLowerCase() == pairingScheme &&
    uri.host.toLowerCase() == pairingHost;

/// A pairing link from a tix QR code: the server, the tenant and the
/// one-time code that is redeemed for an API token.
@immutable
class PairingLink {
  /// The pairing link for [code] in [tenant] at [baseUrl].
  const PairingLink({
    required this.baseUrl,
    required this.tenant,
    required this.code,
  });

  /// Reads [input], a scanned or pasted pairing link. Only the shape and the
  /// version are checked; the server decides whether the code is good.
  ///
  /// Throws [TixErrorKind.badPairingLink] when [input] is not one, and
  /// [TixErrorKind.pairingVersion] when it is a format this app cannot read.
  factory PairingLink.read(String input) {
    final uri = Uri.tryParse(input.trim());
    if (uri == null || !isPairingLink(uri)) {
      throw const TixException(TixErrorKind.badPairingLink);
    }
    final Map<String, String> q;
    try {
      q = uri.queryParameters;
    } on FormatException {
      throw const TixException(TixErrorKind.badPairingLink);
    }
    final version = int.tryParse(q['v'] ?? '');
    if (version == null || version < 1) {
      throw const TixException(TixErrorKind.badPairingLink);
    }
    if (version != pairingVersion) {
      throw const TixException(TixErrorKind.pairingVersion);
    }
    final server = q['server'] ?? '';
    final baseUrl = server.trim() == server ? normalizeServerUrl(server) : null;
    final tenant = q['tenant'] ?? '';
    final code = q['code'] ?? '';
    if (baseUrl == null || !_word.hasMatch(tenant) || !_word.hasMatch(code)) {
      throw const TixException(TixErrorKind.badPairingLink);
    }
    return PairingLink(baseUrl: baseUrl, tenant: tenant, code: code);
  }

  /// The server root, as the connect screen spells it.
  final String baseUrl;

  /// The key of the tenant the code is for.
  final String tenant;

  /// The one-time pairing code; a secret, never stored.
  final String code;

  /// Whether the server is reached without TLS.
  bool get plainHttp => Uri.parse(baseUrl).scheme == 'http';

  /// The server's host and port, as shown on the confirmation.
  String get host => Uri.parse(baseUrl).authority;

  @override
  bool operator ==(Object other) =>
      other is PairingLink &&
      other.baseUrl == baseUrl &&
      other.tenant == tenant &&
      other.code == code;

  @override
  int get hashCode => Object.hash(baseUrl, tenant, code);

  @override
  String toString() => 'PairingLink($baseUrl, $tenant)';
}

/// What redeeming a pairing gave: an API token for a token pairing, or for
/// a sign-in pairing what a sign-in answers (a session or a challenge).
///
/// Read by hand until the pinned tix's OpenAPI document carries it.
@immutable
class PairingResult {
  /// A result of [kind] in [tenantKey].
  const PairingResult({
    required this.kind,
    required this.tenantKey,
    required this.token,
    required this.signIn,
  });

  /// Reads tix's `PairingResult`.
  factory PairingResult.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    return PairingResult(
      kind: json['kind'] is String ? json['kind'] as String : '',
      tenantKey: json['tenant_key'] is String
          ? json['tenant_key'] as String
          : '',
      token: token is Map<String, dynamic>
          ? IssuedToken.fromJson(token).token
          : '',
      signIn: LoginResult.fromJson(json),
    );
  }

  /// What the pairing was: `token` or `sign_in`.
  final String kind;

  /// The tenant the credential works in.
  final String tenantKey;

  /// The API token a token pairing minted, empty for a sign-in pairing.
  final String token;

  /// The session or challenge a sign-in pairing answered.
  final LoginResult signIn;
}
