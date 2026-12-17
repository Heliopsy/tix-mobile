// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/cache/project_eviction.dart';
import 'package:tix_mobile/src/data/cache/response_cache.dart';

void main() {
  const scope = CacheScope('c1', 't1');

  Map<String, Object?> page(List<String> keys) => {
    'items': [
      for (final k in keys) {'key': k, 'name': k},
    ],
  };

  Future<void> seed(ResponseCache cache) async {
    for (final key in [
      'project/infra',
      'project/infra/fields',
      'tasks/infra',
      'task/infra-1',
      'task/INFRA-2',
      'task/infra-1/comments',
      'task/infra-1/tree',
      'view/v1',
      'tasks?{"project":["web"]}',
      'project/web',
      'tasks/web',
      'task/web-1',
      'task/infrastructure-1',
      'workflows',
    ]) {
      await cache.keep(key, {'k': key}, (v) => v);
    }
    for (final list in ProjectEviction.listKeys) {
      await cache.keep(list, page(['infra', 'web']), (v) => v);
    }
  }

  Future<Set<String>> keysIn(CacheStore store, ResponseCache cache) async {
    final out = <String>{};
    for (final key in [
      'project/infra',
      'project/infra/fields',
      'tasks/infra',
      'task/infra-1',
      'task/INFRA-2',
      'task/infra-1/comments',
      'task/infra-1/tree',
      'view/v1',
      'tasks?{"project":["web"]}',
      'project/web',
      'tasks/web',
      'task/web-1',
      'task/infrastructure-1',
      'workflows',
      'sync/outbox',
    ]) {
      if (await store.read(scope, key) != null) out.add(key);
    }
    return out;
  }

  Future<List<String>> listed(CacheStore store, String list) async {
    final text = await store.read(scope, list);
    final data = (jsonDecode(text!) as Map)['data'] as Map;
    return [for (final p in data['items'] as List) (p as Map)['key'] as String];
  }

  for (final (name, make) in [
    ('memory', () async => MemoryCacheStore() as CacheStore),
    (
      'files',
      () async {
        final dir = await Directory.systemTemp.createTemp('tix-eviction-');
        addTearDown(() => dir.delete(recursive: true));
        return FileCacheStore(() async => dir) as CacheStore;
      },
    ),
  ]) {
    group(name, () {
      test('forgetting a project drops it, its tasks and every view, '
          'and keeps the rest and unsent work', () async {
        final store = await make();
        final cache = ResponseCache(store, scope);
        await seed(cache);
        await store.write(scope, 'sync/outbox', '{"queued":1}');
        final forgotten = <Set<String>>[];
        final eviction = ProjectEviction(
          cache,
          onForget: (keys) async => forgotten.add(keys),
        );

        await eviction.forget({'INFRA'});

        expect(await keysIn(store, cache), {
          'project/web',
          'tasks/web',
          'task/web-1',
          'task/infrastructure-1',
          'workflows',
          'sync/outbox',
        });
        for (final list in ProjectEviction.listKeys) {
          expect(await listed(store, list), ['web'], reason: list);
        }
        expect(forgotten, [
          {'INFRA'},
        ]);
      });

      test('forgetting a task drops it and what hangs off it only', () async {
        final store = await make();
        final cache = ResponseCache(store, scope);
        await seed(cache);
        await ProjectEviction(cache).forgetTask('INFRA-1');
        final left = await keysIn(store, cache);
        expect(left, isNot(contains('task/infra-1')));
        expect(left, isNot(contains('task/infra-1/comments')));
        expect(left, isNot(contains('task/infra-1/tree')));
        expect(left, containsAll(['task/INFRA-2', 'tasks/infra']));
      });
    });
  }

  test('forgetting nothing touches nothing', () async {
    final store = MemoryCacheStore();
    final cache = ResponseCache(store, scope);
    await seed(cache);
    var told = false;
    await ProjectEviction(
      cache,
      onForget: (_) async => told = true,
    ).forget(const {});
    expect(told, isFalse);
    expect(await store.read(scope, 'project/infra'), isNotNull);
  });

  test('a rewrite keeps when the copy was kept', () async {
    final store = MemoryCacheStore();
    final cache = ResponseCache(
      store,
      scope,
      now: () => DateTime.utc(2026, 12),
    );
    await cache.keep('projects', page(['infra', 'web']), (v) => v);
    await ProjectEviction(cache).forget({'infra'});
    final entry = jsonDecode((await store.read(scope, 'projects'))!) as Map;
    expect(entry['at'], '2026-12-01T00:00:00.000Z');
  });
}
