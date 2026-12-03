// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show CreateDAVPasswordInput, DAVInfo, DAVPassword, IssuedDAVPassword;

/// Whether this server answers CalDAV and what other apps are set up with
/// (`GET /api/v1/dav`).
typedef DavInfo = DAVInfo;

/// One of the caller's app passwords, without its secret.
typedef DavPassword = DAVPassword;

/// The body of `POST /api/v1/dav/passwords`.
typedef CreateDavPasswordInput = CreateDAVPasswordInput;

/// Which lists an app password shows: tix's `DAVCollections`.
abstract final class DavCollections {
  /// Assigned to me, tix's default.
  static const assigned = 'assigned';

  /// One list per project the person can read.
  static const projects = 'projects';

  /// Both, so a task assigned to the person shows twice.
  static const all = 'all';
}

/// Where other apps reach CalDAV.
extension DavAddress on DAVInfo {
  /// The address other apps use: [url], or [path] on [baseUrl] when the
  /// server does not know its own address.
  String addressOn(String baseUrl) {
    if (url.isNotEmpty) return url;
    final base = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$base${path.isEmpty ? '/dav/' : path}';
  }
}

/// An app password as `dav.password.create` issues it: the only answer that
/// carries [password], which its [toString] leaves out.
@immutable
class IssuedDavPassword {
  /// Wraps the answer [_issued].
  const IssuedDavPassword(this._issued);

  final IssuedDAVPassword _issued;

  /// The password's id.
  String get id => _issued.id;

  /// The secret, shown once.
  String get password => _issued.password;

  /// The name the person gave it.
  String get name => _issued.name;

  /// The user name other apps sign in with.
  String get username => _issued.username;

  /// The CalDAV address, empty when the server does not know its own.
  String get url => _issued.url;

  /// The CalDAV path on the server.
  String get path => _issued.path;

  /// Which lists it shows, one of [DavCollections].
  String get collections => _issued.collections;

  /// Whether other apps may only read.
  bool get readOnly => _issued.readOnly;

  /// When it was issued.
  DateTime? get createdAt => _issued.createdAt;

  /// When it stops working, null for never.
  DateTime? get expiresAt => _issued.expiresAt;

  /// The address other apps use, as [DavAddress.addressOn] reads it.
  String addressOn(String baseUrl) =>
      DAVInfo(url: url, path: path).addressOn(baseUrl);

  @override
  String toString() => 'IssuedDavPassword($id, $name)';
}
