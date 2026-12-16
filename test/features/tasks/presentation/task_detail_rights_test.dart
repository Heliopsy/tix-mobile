// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/events/invalidation.dart';
import 'package:tix_mobile/src/data/events/tix_event.dart';
import 'package:tix_mobile/src/features/tasks/application/task_detail.dart';

import '../../../helpers/fake_tix.dart';
import 'detail/harness.dart';

void main() {
  late FakeTix server;

  void roleInInfra(String role) =>
      server.projects.firstWhere((p) => p['key'] == 'infra')['your_role'] =
          role;

  Finder key(String k) => find.byKey(Key(k));

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(key('task.menu'));
    await tester.pumpAndSettle();
  }

  setUp(() {
    server = FakeTix()..identity = {'role': 'member', 'scopes': <String>[]};
  });

  for (final MapEntry(key: width, value: size) in {
    'compact': tallPhone,
    'expanded': tallDesktop,
  }.entries) {
    group(width, () {
      testWidgets('a viewer reads the task and changes nothing', (
        tester,
      ) async {
        roleInInfra('viewer');
        await pumpTask(tester, server, size: size);

        expect(find.text('Fix login'), findsOneWidget);
        expect(key('task.viewOnly'), findsOneWidget);
        expect(key('description.edit'), findsNothing);
        expect(key('subtask.add'), findsNothing);
        expect(key('dependency.add'), findsNothing);
        expect(key('tag.open'), findsNothing);
        expect(key('tag.remove.auth'), findsNothing);
        expect(key('comment.field'), findsNothing);
        expect(key('comment.send'), findsNothing);
        expect(key('task.star'), findsOneWidget);
        expect(key('task.snooze'), findsOneWidget);

        await tester.tap(key('prop.priority'));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsNothing);
        expect(find.byType(Dialog), findsNothing);

        await openMenu(tester);
        for (final item in [
          'menu.rename',
          'menu.move',
          'menu.comment',
          'menu.moveProject',
          'menu.delete',
          'menu.purge',
        ]) {
          expect(key(item), findsNothing, reason: item);
        }
        for (final item in ['menu.star', 'menu.snooze', 'menu.ref']) {
          expect(key(item), findsOneWidget, reason: item);
        }
      });

      testWidgets('a member edits and comments but cannot delete', (
        tester,
      ) async {
        roleInInfra('member');
        await pumpTask(tester, server, size: size);

        expect(key('task.viewOnly'), findsNothing);
        expect(key('description.edit'), findsOneWidget);
        expect(key('comment.field'), findsOneWidget);
        expect(key('tag.open'), findsOneWidget);

        await openMenu(tester);
        expect(key('menu.rename'), findsOneWidget);
        expect(key('menu.move'), findsOneWidget);
        expect(key('menu.delete'), findsNothing);
        expect(key('menu.purge'), findsNothing);
      });

      testWidgets('a maintainer may delete', (tester) async {
        roleInInfra('maintainer');
        await pumpTask(tester, server, size: size);
        await openMenu(tester);
        expect(key('menu.delete'), findsOneWidget);
        expect(key('menu.purge'), findsOneWidget);
      });
    });
  }

  testWidgets('a grant raises a tenant viewer to edit', (tester) async {
    server.identity = {'role': 'viewer', 'scopes': <String>[]};
    roleInInfra('member');
    await pumpTask(tester, server);
    expect(key('description.edit'), findsOneWidget);
    expect(key('comment.field'), findsOneWidget);
  });

  testWidgets('without a role from the server the tenant role decides', (
    tester,
  ) async {
    await pumpTask(tester, server);
    expect(key('description.edit'), findsOneWidget);
    await openMenu(tester);
    expect(key('menu.rename'), findsOneWidget);
    expect(key('menu.delete'), findsNothing);
  });

  testWidgets('a refused change says the role does not allow it', (
    tester,
  ) async {
    await pumpTask(tester, server);
    server.failures['PATCH /api/v1/tasks/infra-1'] = FakeResponse(
      403,
      envelope('forbidden', 'the role does not carry task:write'),
    );
    await press(tester, key('prop.priority'));
    await press(tester, key('priority.2'));
    expect(
      toast('Your role, or this token, does not allow that here.'),
      findsOneWidget,
    );
  });

  testWidgets('access taken away while open: the task says so and its saved '
      'copy is not drawn again', (tester) async {
    final container = await pumpTask(tester, server);
    expect(find.text('Fix login'), findsOneWidget);
    server.projects.removeWhere((p) => p['key'] == 'infra');
    server.tasks.remove('infra');

    container.invalidate(taskDetailControllerProvider('infra-1'));
    await tester.pumpAndSettle();

    expect(find.byType(ErrorState), findsOneWidget);
    expect(
      find.text('infra-1 is gone, or no longer shared with you.'),
      findsOneWidget,
    );
    expect(find.text('Fix login'), findsNothing);
  });

  test('an access change reaches the task and the lists', () {
    for (final topic in [EventTopics.taskDetail, EventTopics.tasks]) {
      expect(
        topic.any((p) => TixEventTypes.matches(p, 'project.access_changed')),
        isTrue,
      );
    }
    expect(TixEventTypes.all, contains('project.access_changed'));
  });
}
