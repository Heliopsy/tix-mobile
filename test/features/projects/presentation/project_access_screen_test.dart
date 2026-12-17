// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/features/projects/presentation/project_access_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;

  Future<void> pump(
    WidgetTester tester, {
    Size size = phone,
    bool settle = true,
  }) {
    final stores = signedInStores();
    return pumpScreen(
      tester,
      const ProjectAccessScreen(projectKey: 'infra'),
      size: size,
      settle: settle,
      overrides: fakeOverrides(
        server,
        settings: stores.settings,
        secrets: stores.secrets,
      ),
    );
  }

  Finder key(String k) => find.byKey(Key(k));

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f);
    await tester.pumpAndSettle();
    await tester.tap(f);
    await tester.pumpAndSettle();
  }

  Finder toast(String text) =>
      find.descendant(of: find.byType(SnackBar), matching: find.text(text));

  List<Map<String, Object?>> grants() => server.projectGrants['infra'] ?? [];

  setUp(() {
    server = FakeTix()
      ..projectGrants['infra'] = [
        {'subject': 'raj', 'actor_id': 'a1', 'role': 'member'},
        {'subject': 'group:Ops', 'group': 'Ops', 'role': 'viewer'},
      ];
  });

  for (final MapEntry(key: width, value: size) in widths.entries) {
    group(width, () {
      testWidgets('loading, then the restriction and the grants', (
        tester,
      ) async {
        server.gate = Completer<void>();
        await pump(tester, size: size, settle: false);
        expect(find.byType(SkeletonList), findsOneWidget);
        expect(key('access.grant'), findsNothing);
        server.gate!.complete();
        await tester.pumpAndSettle();

        final restricted = tester.widget<TixSwitchRow>(
          key('access.restricted'),
        );
        expect(restricted.value, isFalse);
        expect(
          find.descendant(
            of: key('access.grant.raj'),
            matching: find.text('member'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: key('access.grant.group:Ops'),
            matching: find.text('Group · viewer'),
          ),
          findsOneWidget,
        );
        final person = tester.getTopLeft(key('access.grant.raj'));
        final group = tester.getTopLeft(key('access.grant.group:Ops'));
        expect(person.dy, lessThan(group.dy));
        expect(key('access.grant'), findsOneWidget);
      });

      testWidgets('no grants says so and offers to grant', (tester) async {
        server.projectGrants.remove('infra');
        await pump(tester, size: size);
        expect(key('access.empty'), findsOneWidget);
        expect(
          find.descendant(
            of: key('access.empty'),
            matching: find.text('Grant access'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('a failure shows the error with a retry', (tester) async {
        server.failing['/api/v1/projects/infra/access'] = FakeResponse(
          403,
          envelope('forbidden', 'needs project:write'),
        );
        await pump(tester, size: size);
        expect(find.byType(ErrorState), findsOneWidget);
        expect(key('access.grant'), findsNothing);
        server.failing.clear();
        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(key('access.grant.raj'), findsOneWidget);
      });
    });
  }

  testWidgets('restricting sends it and shows what the server says', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, key('access.restricted'));
    final put = server.requests.lastWhere((r) => r.method == 'PUT');
    expect(put.uri.path, '/api/v1/projects/infra/restriction');
    expect(put.data, {'restricted': true});
    expect(tester.widget<TixSwitchRow>(key('access.restricted')).value, isTrue);
    expect(toast('Only admins and the grants below see infra now.'), findsOne);
  });

  testWidgets('granting a group sends group:NAME and lists it', (tester) async {
    await pump(tester);
    await tap(tester, key('access.grant'));
    await tap(tester, find.text('Group'));
    expect(tester.widget<TixButton>(key('grant.save')).onPressed, isNull);
    await tester.enterText(key('grant.group'), 'Platform');
    await tester.pumpAndSettle();
    await tap(tester, key('access.role.maintainer'));
    await tap(tester, key('grant.save'));

    final put = server.requests.lastWhere((r) => r.method == 'PUT');
    expect(put.uri.path, '/api/v1/projects/infra/grants');
    expect(put.data, {'subject': 'group:Platform', 'role': 'maintainer'});
    expect(key('access.grant.group:Platform'), findsOneWidget);
    expect(toast('group:Platform is now maintainer here.'), findsOneWidget);
  });

  testWidgets('granting a person picks them from the directory', (
    tester,
  ) async {
    server.projectGrants.remove('infra');
    await pump(tester);
    await tap(tester, key('access.grant').first);
    await tester.enterText(key('grant.search'), 'ra');
    await tester.pumpAndSettle();
    expect(key('grant.actor.ana'), findsNothing);
    await tap(tester, key('grant.actor.raj'));
    await tap(tester, key('access.role.viewer'));
    await tap(tester, key('grant.save'));
    final put = server.requests.lastWhere((r) => r.method == 'PUT');
    expect(put.data, {'subject': 'raj', 'role': 'viewer'});
    expect(key('access.grant.raj'), findsOneWidget);
  });

  testWidgets('changing a role sends the subject with the new role', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, key('access.grant.raj'));
    await tap(tester, key('access.role.viewer'));
    await tap(tester, key('access.role.save'));
    final put = server.requests.lastWhere((r) => r.method == 'PUT');
    expect(put.data, {'subject': 'raj', 'role': 'viewer'});
    expect(
      find.descendant(
        of: key('access.grant.raj'),
        matching: find.text('viewer'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('removing is confirmed first', (tester) async {
    await pump(tester);
    await tap(tester, key('access.remove.raj'));
    expect(find.text('Remove the grant of raj?'), findsOneWidget);
    await tap(tester, find.text('Cancel'));
    expect(grants(), hasLength(2));
    await tap(tester, key('access.remove.raj'));
    await tap(tester, key('confirm.ok'));
    final delete = server.requests.lastWhere((r) => r.method == 'DELETE');
    expect(delete.uri.path, '/api/v1/projects/infra/grants/raj');
    expect(grants().map((g) => g['subject']), ['group:Ops']);
    expect(key('access.grant.raj'), findsNothing);
  });

  testWidgets('a refused grant keeps the screen and says why', (tester) async {
    await pump(tester);
    server.failures['PUT /api/v1/projects/infra/grants'] = FakeResponse(
      400,
      envelope('invalid', 'no actor "nobody"'),
    );
    await tap(tester, key('access.grant.raj'));
    await tap(tester, key('access.role.manager'));
    await tap(tester, key('access.role.save'));
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.textContaining('no actor "nobody"'),
      ),
      findsOneWidget,
    );
    expect(key('access.grant.raj'), findsOneWidget);
  });
}
