// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/local/local_engine.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/features/connect/application/connect_flow.dart';

void main() {
  group('defaultInstanceKind', () {
    test('a plain first run with the engine is this device', () {
      expect(
        defaultInstanceKind(offered: true, firstInstance: true, plain: true),
        InstanceKind.local,
      );
    });

    test('anything else is a server', () {
      for (final (offered, first, plain) in [
        (false, true, true),
        (true, false, true),
        (true, true, false),
      ]) {
        expect(
          defaultInstanceKind(
            offered: offered,
            firstInstance: first,
            plain: plain,
          ),
          InstanceKind.remote,
          reason: '$offered $first $plain',
        );
      }
    });
  });

  group('suggestedLocalTenantKey', () {
    test('suggests local beside other tenants', () {
      expect(
        suggestedLocalTenantKey(const [
          TenantRef(key: 'default', name: 'Default'),
        ]),
        'local',
      );
    });

    test('suggests nothing when local is taken', () {
      expect(
        suggestedLocalTenantKey(const [TenantRef(key: 'local', name: 'Mine')]),
        isNull,
      );
    });
  });
}
