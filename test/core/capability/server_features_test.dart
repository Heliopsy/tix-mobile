// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/capability/server_features.dart';

void main() {
  test('tenant icons start at their release', () {
    final (major, minor, patch) = tenantIconsSince;
    expect(supportsTenantIcons('v$major.$minor.$patch'), isTrue);
    expect(supportsTenantIcons('$major.$minor.${patch + 1}'), isTrue);
    expect(supportsTenantIcons('v$major.${minor + 1}.0-rc.1'), isTrue);
    expect(supportsTenantIcons('v1.0.0'), isTrue);
    expect(supportsTenantIcons('v0.60.0'), isFalse);
    expect(supportsTenantIcons('v0.9.9'), isFalse);
  });

  test('actor pictures start at tix v0.75.0', () {
    expect(supportsAvatars('v0.75.0'), isTrue);
    expect(supportsAvatars('0.75.1'), isTrue);
    expect(supportsAvatars('v0.76.0-rc.1'), isTrue);
    expect(supportsAvatars('v1.0.0'), isTrue);
    expect(supportsAvatars('v0.74.9'), isFalse);
    expect(supportsAvatars('v0.9.9'), isFalse);
  });

  test('a version the app cannot read is taken to have them', () {
    expect(supportsTenantIcons('dev'), isTrue);
    expect(supportsTenantIcons(''), isTrue);
    expect(supportsAvatars('dev'), isTrue);
    expect(supportsAvatars(''), isTrue);
  });

  test('pairing starts at its release', () {
    final (major, minor, patch) = pairingSince;
    expect(pairingSince, (0, 75, 0));
    expect(supportsPairing('v$major.$minor.$patch'), isTrue);
    expect(supportsPairing('v$major.${minor + 1}.0'), isTrue);
    expect(supportsPairing('v0.74.9'), isFalse);
    expect(supportsPairing('dev'), isTrue);
  });

  test('project access starts at its release', () {
    final (major, minor, patch) = projectAccessSince;
    expect(supportsProjectAccess('v$major.$minor.$patch'), isTrue);
    expect(supportsProjectAccess('v$major.${minor + 1}.0-rc.1'), isTrue);
    expect(supportsProjectAccess('v1.0.0'), isTrue);
    expect(supportsProjectAccess('v0.74.9'), isFalse);
    expect(supportsProjectAccess('v0.9.9'), isFalse);
    expect(supportsProjectAccess('dev'), isTrue);
  });

  test('the activity filter starts at v0.78.0 or a build past v0.77.0', () {
    expect(supportsActivityFilter('v0.78.0'), isTrue);
    expect(supportsActivityFilter('v0.79.2'), isTrue);
    expect(supportsActivityFilter('v0.77.0-4-g725a6115'), isTrue);
    expect(supportsActivityFilter('v0.77.0'), isFalse);
    expect(supportsActivityFilter('v0.76.3-9-gabc1234'), isFalse);
    expect(supportsActivityFilter('v0.75.0'), isFalse);
    expect(supportsActivityFilter('dev'), isTrue);
  });
}
