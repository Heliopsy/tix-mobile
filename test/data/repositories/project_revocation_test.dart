// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/cache/project_eviction.dart';
import 'package:tix_mobile/src/data/cache/response_cache.dart';
import 'package:tix_mobile/src/data/models/project_rights.dart';
import 'package:tix_mobile/src/data/repositories/projects_repository.dart';
import 'package:tix_mobile/src/data/repositories/tasks_repository.dart';

import '../../helpers/fake_tix.dart';

void main() {
  const scope = CacheScope('c1', 'default');
  late FakeTix server;
  late MemoryCacheStore store;
  late List<Set<String>> forgotten;

  ResponseCache cache() => ResponseCache(store, scope);

  ProjectEviction eviction(ResponseCache c) =>
      ProjectEviction(c, onForget: (keys) async => forgotten.add(keys));

  TasksRepository tasks() {
    final c = cache();
    return TasksRepository(
      server.factory('https://tix.example', const BearerCredential('tok')),
      c,
      eviction: eviction(c),
    );
  }

  ProjectsRepository projects() {
    final c = cache();
    return ProjectsRepository(
      server.factory('https://tix.example', const BearerCredential('tok')),
      c,
      eviction: eviction(c),
    );
  }

  void hide(String key) => server.projects.removeWhere((p) => p['key'] == key);

  Future<bool> kept(String key) async => await store.read(scope, key) != null;

  setUp(() {
    server = FakeTix();
    store = MemoryCacheStore();
    forgotten = [];
  });

  group('the project list', () {
    test('a project the whole list stops naming is forgotten with its '
        'tasks', () async {
      final repo = tasks();
      await repo.projects();
      await repo.tasks('infra');
      await repo.task('infra-1');
      hide('infra');

      final page = await tasks().projects();

      expect(page.items.map((p) => p.key), ['web']);
      expect(await kept('tasks/infra'), isFalse);
      expect(await kept('task/infra-1'), isFalse);
      expect(forgotten, [
        {'infra'},
      ]);
      final later = tasks();
      expect((await later.cachedProjects())!.items.map((p) => p.key), ['web']);
      expect(await later.cachedTasks('infra'), isNull);
      expect(await later.cachedTask('infra-1'), isNull);
    });

    test('an archived project, still shown, is kept', () async {
      final repo = tasks();
      await repo.projects();
      await repo.tasks('infra');
      server.listLeavesOut.add('infra');

      await tasks().projects();

      expect(await kept('tasks/infra'), isTrue);
      expect(forgotten, isEmpty);
      expect(
        server.requests.map((r) => '${r.method} ${r.uri.path}'),
        contains('GET /api/v1/projects/infra'),
      );
    });

    test('a list with more pages forgets nothing', () async {
      final repo = tasks();
      await repo.projects();
      await repo.tasks('web');
      server.pageSize = 1;

      final page = await tasks().projects();

      expect(page.nextCursor, isNotNull);
      expect(await kept('tasks/web'), isTrue);
      expect(forgotten, isEmpty);
    });

    test('the saved copy served offline forgets nothing', () async {
      final repo = tasks();
      await repo.projects();
      await repo.tasks('infra');
      server.offline = true;

      final page = await tasks().projects();

      expect(page.items.map((p) => p.key), ['infra', 'web']);
      expect(await kept('tasks/infra'), isTrue);
      expect(forgotten, isEmpty);
    });

    test('the offline sync list forgets what it no longer names', () async {
      final repo = tasks();
      await repo.allProjects();
      await repo.tasks('infra');
      hide('infra');

      final all = await tasks().allProjects();

      expect(all.map((p) => p.key), ['web']);
      expect(await kept('tasks/infra'), isFalse);
      expect(forgotten, [
        {'infra'},
      ]);
    });

    test('the archived list forgets without asking again', () async {
      final repo = tasks();
      await repo.projects(archived: true);
      await repo.tasks('infra');
      hide('infra');
      final before = server.requests.length;

      await tasks().projects(archived: true);

      expect(server.requests.length, before + 1);
      expect(await kept('tasks/infra'), isFalse);
    });
  });

  group('not found', () {
    test("a project's tasks answering not found forget the project and "
        'name it', () async {
      final repo = tasks();
      await repo.projects();
      await repo.tasks('infra');
      server.failing['/api/v1/tasks'] = FakeResponse(
        404,
        envelope('not_found', 'project "infra"'),
      );

      final error = await tasks()
          .tasks('infra')
          .then<Object?>((_) => null, onError: (Object e) => e);

      expect(error, isA<TixException>());
      expect((error! as TixException).project, 'infra');
      expect(await kept('tasks/infra'), isFalse);
      final saved = await tasks().cachedProjects();
      expect(saved!.items.map((p) => p.key), ['web']);
    });

    test('a task answering not found forgets that task only', () async {
      final repo = tasks();
      await repo.tasks('infra');
      await repo.task('infra-1');
      await repo.task('infra-2');
      server.failures['GET /api/v1/tasks/infra-1'] = FakeResponse(
        404,
        envelope('not_found', 'task "infra-1"'),
      );

      await expectLater(
        tasks().task('infra-1'),
        throwsA(isA<TixException>().having((e) => e.task, 'task', 'infra-1')),
      );
      expect(await kept('task/infra-1'), isFalse);
      expect(await kept('task/infra-2'), isTrue);
      expect(await kept('tasks/infra'), isTrue);
      expect(forgotten, isEmpty);
    });

    test('a project answering not found is forgotten', () async {
      await projects().project('infra');
      await tasks().tasks('infra');
      hide('infra');

      await expectLater(
        projects().project('infra'),
        throwsA(
          isA<TixException>().having((e) => e.project, 'project', 'infra'),
        ),
      );
      expect(await kept('project/infra'), isFalse);
      expect(await kept('tasks/infra'), isFalse);
      expect(await projects().cachedProject('infra'), isNull);
    });

    test('a refusal that is not not-found keeps the saved copies', () async {
      await projects().project('infra');
      server.failures['GET /api/v1/projects/infra'] = FakeResponse(
        403,
        envelope('forbidden', 'nope'),
      );
      await expectLater(
        projects().project('infra'),
        throwsA(isA<TixException>()),
      );
      expect(await kept('project/infra'), isTrue);
      expect(forgotten, isEmpty);
    });
  });

  group('access', () {
    test('reads the restriction and the grants', () async {
      server.projectGrants['infra'] = [
        {'subject': 'raj', 'actor_id': 'a1', 'role': 'viewer'},
        {'subject': 'group:Ops', 'group': 'Ops', 'role': 'member'},
      ];
      final access = await projects().access('infra');
      expect(server.requests.last.uri.path, '/api/v1/projects/infra/access');
      expect(access.restricted, isFalse);
      expect(access.grants.map((g) => (g.subject, g.projectRole)), [
        ('raj', ProjectRole.viewer),
        ('group:Ops', ProjectRole.member),
      ]);
    });

    test('grants by subject and role', () async {
      final grant = await projects().grant(
        'infra',
        'group:Ops',
        ProjectRole.maintainer,
      );
      final sent = server.requests.last;
      expect(
        '${sent.method} ${sent.uri.path}',
        'PUT /api/v1/projects/infra/grants',
      );
      expect(sent.data, {'subject': 'group:Ops', 'role': 'maintainer'});
      expect(grant.projectRole, ProjectRole.maintainer);
    });

    test('removes a grant by subject, a group one escaped', () async {
      server.projectGrants['infra'] = [
        {'subject': 'group:Ops', 'group': 'Ops', 'role': 'member'},
      ];
      await projects().ungrant('infra', 'group:Ops');
      final sent = server.requests.last;
      expect(sent.method, 'DELETE');
      expect(sent.uri.path, '/api/v1/projects/infra/grants/group%3AOps');
      expect(server.projectGrants['infra'], isEmpty);
    });

    test('restricts and opens', () async {
      final p = await projects().restrict('infra', restricted: true);
      final sent = server.requests.last;
      expect(
        '${sent.method} ${sent.uri.path}',
        'PUT /api/v1/projects/infra/restriction',
      );
      expect(sent.data, {'restricted': true});
      expect(p.restricted, isTrue);
    });
  });
}
