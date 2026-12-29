// SPDX-License-Identifier: AGPL-3.0-or-later

/// What a tix server offers by the version it reports, so the app degrades
/// against a server older than the one tix.lock pins.
library;

/// The first tix release with tenant icons (`tenant.icon` and the icon
/// fields of `tenant.update`).
const tenantIconsSince = (0, 61, 0);

/// Whether a server reporting [version] has tenant icons. A version the
/// app cannot read, such as a development build, is taken to have them.
bool supportsTenantIcons(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, tenantIconsSince) >= 0;
}

/// The first tix release with per-project roles and grants (`your_role`,
/// `project.access`, `project.grant`, `project.ungrant`, `project.restrict`).
const projectAccessSince = (0, 75, 0);

/// Whether a server reporting [version] has per-project access. A version
/// the app cannot read, such as a development build, is taken to have it.
bool supportsProjectAccess(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, projectAccessSince) >= 0;
}

/// The first tix release with actor pictures (`actor.avatar`,
/// `actor.avatar.set` and `actor.avatar.remove`).
const avatarsSince = (0, 75, 0);

/// Whether a server reporting [version] has actor pictures. A version the
/// app cannot read is taken to have them.
bool supportsAvatars(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, avatarsSince) >= 0;
}

/// The first tix release with QR pairing (`pairing.redeem`).
const pairingSince = (0, 75, 0);

/// Whether a server reporting [version] can redeem a pairing code. A
/// version the app cannot read, such as a development build, is taken to
/// have it.
bool supportsPairing(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, pairingSince) >= 0;
}

/// The first tix release that answers the activity filter on the server
/// (`filter` and `display` on `audit.list`, and `audit.facets`).
const activityFilterSince = (0, 78, 0);

/// Whether a server reporting [version] answers the activity filter. A
/// version the app cannot read is taken to have it.
bool supportsActivityFilter(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, activityFilterSince) >= 0;
}

/// The first tix release that marks runs of work on `audit.list`
/// (`fold`) and words Activity's sentences and facet labels in the
/// language the request asks for.
const activityRunsSince = (0, 79, 0);

/// Whether a server reporting [version] marks Activity's runs and words
/// its facet labels in the reader's language. A version the app cannot
/// read is taken to do both.
bool supportsActivityRuns(String version) {
  final parsed = _parse(version);
  if (parsed == null) return true;
  return _compare(parsed, activityRunsSince) >= 0;
}

(int, int, int)? _parse(String version) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)').firstMatch(version.trim());
  if (m == null) return null;
  return (int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
}

int _compare((int, int, int) a, (int, int, int) b) {
  if (a.$1 != b.$1) return a.$1.compareTo(b.$1);
  if (a.$2 != b.$2) return a.$2.compareTo(b.$2);
  return a.$3.compareTo(b.$3);
}
