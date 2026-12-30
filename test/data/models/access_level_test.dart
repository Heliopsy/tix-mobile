// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show LevelCeilingReport;
import 'package:tix_mobile/src/data/models/access.dart';
import 'package:tix_mobile/src/data/models/actor.dart';

Access _access({
  List<String> features = const [],
  LevelCeilingReport? ceilings,
  String visibility = '',
}) => Access(
  Actor(
    id: 'me',
    features: features,
    ceilings: ceilings,
    effectiveVisibility: visibility,
  ),
);

void main() {
  test('levels parse by name, ignoring case and space', () {
    expect(AccessLevel.parse(' Confidential '), AccessLevel.confidential);
    expect(AccessLevel.parse(''), isNull);
    expect(AccessLevel.parse('secret'), isNull);
  });

  test('upTo lists the scale up to a ceiling, least sensitive first', () {
    expect(AccessLevel.upTo(AccessLevel.internal), [
      AccessLevel.public,
      AccessLevel.internal,
    ]);
    expect(AccessLevel.upTo(AccessLevel.restricted), AccessLevel.values);
  });

  group('with task-access-levels off', () {
    test('there is no ceiling and no level to offer', () {
      final access = _access(
        ceilings: const LevelCeilingReport(defaultValue: 'internal'),
      );
      expect(access.levelsOn, isFalse);
      expect(access.ceilingIn('p1'), isNull);
      expect(access.levelsIn('p1'), isEmpty);
      expect(access.explainOn, isFalse);
    });
  });

  group('with task-access-levels on', () {
    test('a project of its own beats the default', () {
      final access = _access(
        features: const [levelsFlag],
        ceilings: const LevelCeilingReport(
          defaultValue: 'internal',
          projects: {'p2': 'confidential'},
        ),
      );
      expect(access.ceilingIn('p1'), AccessLevel.internal);
      expect(access.ceilingIn('p2'), AccessLevel.confidential);
      expect(access.levelsIn('p1'), [AccessLevel.public, AccessLevel.internal]);
      expect(access.explainOn, isTrue);
    });

    test('no ceilings reads every level, as for an admin', () {
      final access = _access(features: const [levelsFlag]);
      expect(access.ceilingIn('p1'), AccessLevel.restricted);
      expect(access.levelsIn('p1'), AccessLevel.values);
    });
  });

  group('effective visibility', () {
    test('is null while agent-visibility is off', () {
      expect(_access(visibility: 'assigned').effectiveVisibility, isNull);
    });

    test('reads a combined mode, and grant when empty', () {
      expect(
        _access(
          features: const [visibilityFlag],
          visibility: 'claimable+assigned',
        ).effectiveVisibility,
        [VisibilityMode.claimable, VisibilityMode.assigned],
      );
      expect(_access(features: const [visibilityFlag]).effectiveVisibility, [
        VisibilityMode.grant,
      ]);
    });
  });
}
