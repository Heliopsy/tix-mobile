// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fake_tix.dart';
import 'harness.dart';

/// An explanation as `GET /access/explain` answers it, with [verdict].
Map<String, Object?> explanation(String verdict) => {
  'action': 'task.read',
  'allowed': verdict == 'allowed',
  'verdict': verdict,
  'subject': {'kind': 'person', 'credential': 'a sign-in'},
  'target': {'kind': 'task', 'ref': 'infra-1', 'level': 'confidential'},
  'factors': [
    {
      'factor': 'tenant_role',
      'outcome': 'passes',
      'summary': 'member of the tenant',
    },
    {
      'factor': 'ceiling',
      'outcome': verdict == 'allowed' ? 'passes' : 'refuses',
      'summary': 'internal on infra',
      'source': 'the member role default',
    },
    {'factor': 'visibility', 'outcome': 'off'},
  ],
  if (verdict != 'allowed')
    'refusal': {
      'factor': 'ceiling',
      'outcome': 'refuses',
      'summary': 'infra-1 is confidential and the ceiling on infra is internal',
      'fix': 'a grant with ceiling confidential on project infra',
    },
};

void main() {
  late FakeTix server;

  setUp(() => server = FakeTix());

  void levelsOn({String ceiling = 'internal', String level = 'internal'}) {
    server.identity = {
      'scopes': ['*'],
      'features': ['task-access-levels'],
      'ceilings': {'default': ceiling},
    };
    server.tasks['infra']!.first['level'] = level;
  }

  void answerExplain(String verdict) => server.routes.add((o, path, _) {
    if (o.method != 'GET' || path != '/api/v1/access/explain') return null;
    return FakeResponse(200, explanation(verdict));
  });

  void answerLevel() => server.routes.add((o, path, _) {
    if (o.method != 'PUT' || path != '/api/v1/tasks/infra-1/level') return null;
    final task = server.tasks['infra']!.first;
    task['level'] = (o.data as Map<String, dynamic>)['level'];
    return FakeResponse(200, task);
  });

  group('with the flags off', () {
    testWidgets('the task screen has no level and no access row', (
      tester,
    ) async {
      server.tasks['infra']!.first['level'] = 'confidential';
      await pumpTask(tester, server);
      expect(find.byKey(const Key('prop.level')), findsNothing);
      expect(find.byKey(const Key('prop.access')), findsNothing);
      expect(find.byKey(const Key('mark.level.confidential')), findsNothing);
      expect(server.requestsTo('/access/explain'), isEmpty);
    });
  });

  group('with task-access-levels on', () {
    testWidgets('the level shows, public included', (tester) async {
      levelsOn(level: 'public');
      await pumpTask(tester, server);
      expect(
        find.descendant(
          of: find.byKey(const Key('prop.level')),
          matching: find.byKey(const Key('mark.level.public')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('the picker stops at the reader ceiling', (tester) async {
      levelsOn();
      answerLevel();
      await pumpTask(tester, server);
      await press(tester, find.byKey(const Key('prop.level')));
      expect(find.byKey(const Key('level.public')), findsOneWidget);
      expect(find.byKey(const Key('level.internal')), findsOneWidget);
      expect(find.byKey(const Key('level.confidential')), findsNothing);
      expect(find.byKey(const Key('level.restricted')), findsNothing);

      await press(tester, find.byKey(const Key('level.public')));
      expect(bodies(server, 'PUT', '/tasks/infra-1/level'), [
        {'level': 'public'},
      ]);
      expect(toast('Access level set to public'), findsOneWidget);
    });

    testWidgets('a wider ceiling offers more', (tester) async {
      levelsOn(ceiling: 'restricted');
      await pumpTask(tester, server);
      await press(tester, find.byKey(const Key('prop.level')));
      expect(find.byKey(const Key('level.restricted')), findsOneWidget);
    });

    testWidgets('a refused level rolls back and offers Why?', (tester) async {
      levelsOn(ceiling: 'confidential');
      answerExplain('refused');
      server.failures['PUT /api/v1/tasks/infra-1/level'] = FakeResponse(
        403,
        envelope('forbidden', 'level is above your ceiling'),
      );
      await pumpTask(tester, server);
      await press(tester, find.byKey(const Key('prop.level')));
      await press(tester, find.byKey(const Key('level.confidential')));
      expect(
        find.descendant(
          of: find.byKey(const Key('prop.level')),
          matching: find.byKey(const Key('mark.level.internal')),
        ),
        findsOneWidget,
      );
      expect(find.text('Why?'), findsOneWidget);

      await tester.tap(find.byKey(const Key('toast.action')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('verdict.refused')), findsOneWidget);
      expect(server.requestsTo('/access/explain').single.uri.queryParameters, {
        'target': 'infra-1',
        'action': 'level',
      });
    });
  });

  group('the access sheet', () {
    for (final verdict in ['allowed', 'refused', 'hidden']) {
      testWidgets('draws a verdict of $verdict', (tester) async {
        levelsOn();
        answerExplain(verdict);
        await pumpTask(tester, server);
        await press(tester, find.byKey(const Key('access.open')));
        expect(find.byKey(Key('verdict.$verdict')), findsOneWidget);
        expect(find.byKey(const Key('explain.credential')), findsOneWidget);
        expect(find.byKey(const Key('factor.0.tenant_role')), findsOneWidget);
        expect(find.byKey(const Key('factor.1.ceiling')), findsOneWidget);
        expect(find.byKey(const Key('factor.2.visibility')), findsOneWidget);
        if (verdict == 'allowed') {
          expect(find.byKey(const Key('explain.refusal')), findsNothing);
        } else {
          expect(
            find.text(
              'infra-1 is confidential and the ceiling on infra is internal',
            ),
            findsOneWidget,
          );
          expect(
            find.text('a grant with ceiling confidential on project infra'),
            findsOneWidget,
          );
        }
      });
    }

    testWidgets('asks again for another action', (tester) async {
      levelsOn();
      answerExplain('allowed');
      await pumpTask(tester, server);
      await press(tester, find.byKey(const Key('access.open')));
      expect(server.requestsTo('/access/explain').single.uri.queryParameters, {
        'target': 'infra-1',
      });
      await press(tester, find.text('claim it'));
      expect(server.requestsTo('/access/explain').last.uri.queryParameters, {
        'target': 'infra-1',
        'action': 'claim',
      });
    });
  });
}
