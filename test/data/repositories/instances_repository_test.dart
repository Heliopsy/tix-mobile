// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/data/repositories/instances_repository.dart';

import '../../helpers/stores.dart';

void main() {
  late MemoryKeyValueStore settings;
  late MemorySecretStore secrets;
  late InstancesRepository repo;
  final now = DateTime.utc(2026, 11, 8);

  setUp(() {
    settings = MemoryKeyValueStore();
    secrets = MemorySecretStore();
    repo = InstancesRepository(settings, secrets, now: () => now);
  });

  Instance remote(String id, String url) => Instance(
    id: id,
    name: id,
    kind: InstanceKind.remote,
    baseUrl: url,
    createdAt: now,
  );

  Connection token(String id, String instance, {String tenant = 'default'}) =>
      Connection(
        id: id,
        instanceId: instance,
        kind: ConnectionKind.token,
        handle: 'ana',
        tenantKey: tenant,
        createdAt: now,
      );

  group('migration from 0.1', () {
    void legacy() {
      settings.values['contexts'] = jsonEncode([
        {
          'id': 'w',
          'name': 'Work',
          'base_url': 'https://w.example',
          'handle': 'ana',
        },
        {'id': 'h', 'name': 'Home', 'base_url': 'https://h.example'},
        {
          'id': 'w2',
          'name': 'Work bot',
          'base_url': 'https://w.example',
          'handle': 'bot',
        },
      ]);
      settings.values['contexts.active'] = 'h';
      secrets.values
        ..['token.w'] = 'tw'
        ..['token.h'] = 'th'
        ..['token.w2'] = 'tw2';
    }

    test('servers become token connections on shared instances', () async {
      legacy();
      await repo.migrate();
      final instances = repo.instances();
      expect(instances.map((i) => i.baseUrl), [
        'https://w.example',
        'https://h.example',
      ]);
      expect(instances.first.name, 'Work');
      expect(instances.every((i) => i.kind == InstanceKind.remote), isTrue);
      final connections = repo.connections();
      expect(connections.map((c) => c.id), ['w', 'h', 'w2']);
      expect(connections.map((c) => c.label), ['Work', 'Home', 'Work bot']);
      expect(connections.map((c) => c.handle), ['ana', '', 'bot']);
      expect(
        connections.every((c) => c.kind == ConnectionKind.token && c.pinned),
        isTrue,
      );
      expect(repo.connectionsOf(instances.first.id).map((c) => c.id), [
        'w',
        'w2',
      ]);
      expect(repo.active(), const ContextRef(connectionId: 'h'));
      expect(repo.recents(), [const ContextRef(connectionId: 'h')]);
    });

    test('no token moves and the old keys stay for a downgrade', () async {
      legacy();
      final before = Map.of(secrets.values);
      final oldList = settings.values['contexts'];
      await repo.migrate();
      expect(secrets.values, before);
      final found = {
        for (final c in repo.connections()) c.label: await repo.secret(c),
      };
      expect(found, {'Work': 'tw', 'Home': 'th', 'Work bot': 'tw2'});
      expect(settings.values['contexts'], oldList);
      expect(settings.values['contexts.active'], 'h');
      expect(settings.values['storage.version'], '2');
    });

    test('runs once', () async {
      legacy();
      await repo.migrate();
      await repo.removeConnection('h');
      await repo.migrate();
      expect(repo.connection('h'), isNull);
    });

    test('nothing saved migrates to nothing', () async {
      await repo.migrate();
      expect(repo.instances(), isEmpty);
      expect(repo.active(), isNull);
      expect(settings.values['storage.version'], '2');
    });

    test('a stale active id is dropped', () {
      final m = migrateServers(
        jsonEncode([
          {'id': 'a', 'name': 'A', 'base_url': 'https://a'},
        ]),
        'gone',
        now,
      );
      expect(m.active, isNull);
      expect(m.connections.single.createdAt, now);
    });
  });

  test(
    'save keeps the secret out of settings and replaces the same identity',
    () async {
      final i = remote('i', 'https://a');
      final first = await repo.save(
        instance: i,
        connection: token('c1', 'i'),
        secret: 's1',
      );
      final second = await repo.save(
        instance: i,
        connection: token('c2', 'i'),
        secret: 's2',
      );
      expect(second.id, first.id);
      expect(repo.connections(), hasLength(1));
      expect(secrets.values, {'token.c1': 's2'});
      expect(settings.values.values.any((v) => v.contains('s2')), isFalse);
      await repo.save(
        instance: i,
        connection: token('c3', 'i', tenant: 'acme'),
        secret: 's3',
      );
      expect(repo.connectionsOf('i'), hasLength(2));
      expect(repo.remoteAt('https://a')?.id, 'i');
      expect(repo.remoteAt('https://b'), isNull);
      expect(repo.instances(), hasLength(1));
    },
  );

  test('a tenant not known matches no other connection', () async {
    final i = remote('i', 'https://a');
    await repo.save(
      instance: i,
      connection: token('c1', 'i', tenant: ''),
      secret: 's1',
    );
    final second = await repo.save(
      instance: i,
      connection: token('c2', 'i', tenant: ''),
      secret: 's2',
    );
    expect(second.id, 'c2');
    expect(repo.connectionsOf('i').map((c) => c.id), ['c1', 'c2']);
    expect(secrets.values, {'token.c1': 's1', 'token.c2': 's2'});
  });

  test('sign-in secrets live under their own key', () async {
    final c = await repo.save(
      instance: remote('i', 'https://a'),
      connection: token('s', 'i').copyWith(kind: ConnectionKind.signIn),
      secret: 'sess',
    );
    expect(secrets.values, {'session.s': 'sess'});
    await repo.writeSecret(c, 'sess2');
    expect(await repo.secret(c), 'sess2');
  });

  test(
    'a sign-in without its session is marked refused on start, once',
    () async {
      Connection signIn(String id, String instance) =>
          token(id, instance).copyWith(kind: ConnectionKind.signIn);
      final kept = await repo.save(
        instance: remote('i', 'https://a'),
        connection: signIn('kept', 'i'),
        secret: 'sess',
      );
      final lost = await repo.save(
        instance: remote('i', 'https://a'),
        connection: signIn('lost', 'i').copyWith(email: 'b@example.com'),
        secret: 'gone',
      );
      final tok = await repo.save(
        instance: remote('i', 'https://a'),
        connection: token('tok', 'i', tenant: 'acme'),
        secret: 'gone',
      );
      await repo.deleteSecret(lost);
      await repo.deleteSecret(tok);

      await repo.migrate();

      expect(repo.connection(lost.id)?.refusedAt, now);
      expect(repo.connection(kept.id)?.refused, isFalse);
      expect(repo.connection(tok.id)?.refused, isFalse);

      await repo.deleteSecret(kept);
      await repo.migrate();
      expect(repo.connection(kept.id)?.refused, isFalse);
    },
  );

  test('activate records recents, newest first, at most eight', () async {
    for (var n = 0; n < 10; n++) {
      await repo.save(
        instance: remote('i$n', 'https://$n'),
        connection: token('c$n', 'i$n'),
        secret: 's',
      );
      await repo.activate(ContextRef(connectionId: 'c$n'));
    }
    await repo.activate(const ContextRef(connectionId: 'c5'));
    final recents = repo.recents().map((r) => r.connectionId).toList();
    expect(recents, hasLength(InstancesRepository.recentLimit));
    expect(recents.first, 'c5');
    expect(recents.where((r) => r == 'c5'), hasLength(1));
    expect(repo.instance('i5')!.lastUsedAt, now);
    expect(repo.connection('c5')!.lastUsedAt, now);
    await repo.activate(const ContextRef(connectionId: 'nope'));
    expect(repo.active()!.connectionId, 'c5');
  });

  group('a refusal another isolate recorded', () {
    late Map<String, String> disk;
    late InstancesRepository app;
    late InstancesRepository other;

    setUp(() async {
      await repo.save(
        instance: remote('i', 'https://a'),
        connection: token('a', 'i'),
        secret: 'x',
      );
      disk = settings.values;
      app = InstancesRepository(CachedKeyValueStore(disk), secrets);
      other = InstancesRepository(CachedKeyValueStore(disk), secrets);
      await other.update(other.connection('a')!.copyWith(refusedAt: now));
      expect(app.connection('a')?.refused, isFalse);
    });

    test('survives activating the connection', () async {
      await app.activate(const ContextRef(connectionId: 'a'));
      expect(other.connection('a'), isNotNull);
      await other.reload();
      expect(other.connection('a')?.refusedAt, now);
      expect(other.connection('a')?.lastUsedAt, isNotNull);
      expect(app.connection('a')?.refusedAt, now);
    });

    test('survives an update read before it', () async {
      final stale = app.connection('a')!;
      await app.update(stale.copyWith(label: 'Work'));
      await other.reload();
      expect(other.connection('a')?.refusedAt, now);
      expect(other.connection('a')?.label, 'Work');
    });

    test('is cleared by saving a new secret', () async {
      await app.save(
        instance: remote('i', 'https://a'),
        connection: app.connection('a')!,
        secret: 'y',
      );
      await other.reload();
      expect(other.connection('a')?.refused, isFalse);
    });
  });

  test('removing the active connection falls back to a recent one', () async {
    final i = remote('i', 'https://a');
    await repo.save(instance: i, connection: token('a', 'i'), secret: 'x');
    await repo.save(
      instance: remote('j', 'https://b'),
      connection: token('b', 'j'),
      secret: 'y',
    );
    await repo.save(
      instance: i,
      connection: token('c', 'i', tenant: 't'),
      secret: 'z',
    );
    await repo.activate(const ContextRef(connectionId: 'b'));
    await repo.activate(const ContextRef(connectionId: 'a'));
    await repo.removeConnection('a');
    expect(repo.active()!.connectionId, 'b');
    expect(repo.instance('i'), isNotNull);
    await repo.removeConnection('b');
    expect(repo.instance('j'), isNull);
    expect(repo.active(), const ContextRef(connectionId: 'c', tenantKey: 't'));
    await repo.removeInstance('i');
    expect(repo.active(), isNull);
    expect(repo.instances(), isEmpty);
    expect(secrets.values, isEmpty);
    await repo.removeConnection('gone');
  });

  test('local instances are found by path', () async {
    final l = Instance(
      id: 'l',
      name: 'Notes',
      kind: InstanceKind.local,
      dbPath: '/n.db',
      createdAt: now,
    );
    await repo.save(instance: l, connection: token('k', 'l'), secret: 't');
    expect(repo.localAt('/n.db')?.id, 'l');
    expect(repo.localAt('/m.db'), isNull);
    expect(repo.instance('l')!.location, '/n.db');
    expect(repo.instance('l')!.host, '');
    expect(InstancesRepository.newId(), isNot(InstancesRepository.newId()));
  });

  group('saved addresses', () {
    void saved(List<Instance> instances, List<Connection> connections) {
      settings.values
        ..['storage.version'] = '2'
        ..['instances'] = jsonEncode([for (final i in instances) i.toJson()])
        ..['connections'] = jsonEncode([
          for (final c in connections) c.toJson(),
        ]);
    }

    test(
      'a trailing slash is dropped and the twin folded in on start',
      () async {
        final local = Instance(
          id: 'l',
          name: 'Notes',
          kind: InstanceKind.local,
          dbPath: '/n.db/',
          createdAt: now,
        );
        saved(
          [
            remote('a', 'https://tix.example.com/'),
            local,
            remote('b', 'https://tix.example.com'),
            remote('c', 'http://home.example//'),
          ],
          [
            token('ka', 'a'),
            token('kb', 'b', tenant: 'acme'),
            token('kc', 'c'),
            token('kl', 'l'),
          ],
        );
        secrets.values
          ..['token.ka'] = 'ta'
          ..['token.kb'] = 'tb';
        await repo.migrate();
        expect(
          {for (final i in repo.instances()) i.id: i.location},
          {
            'a': 'https://tix.example.com',
            'l': '/n.db/',
            'c': 'http://home.example',
          },
        );
        expect(
          {for (final c in repo.connections()) c.id: c.instanceId},
          {'ka': 'a', 'kb': 'a', 'kc': 'c', 'kl': 'l'},
        );
        expect(secrets.values, {'token.ka': 'ta', 'token.kb': 'tb'});
      },
    );

    test('tidy addresses are left alone', () async {
      saved([remote('a', 'https://tix.example.com')], [token('ka', 'a')]);
      final before = Map.of(settings.values);
      await repo.migrate();
      expect(settings.values, before);
    });

    test('remoteAt finds an instance however its address is spelled', () async {
      await repo.save(
        instance: remote('a', 'https://tix.example.com'),
        connection: token('ka', 'a'),
        secret: 't',
      );
      for (final spelling in [
        'https://tix.example.com/',
        ' tix.example.com// ',
        'https://tix.example.com/api/v1',
      ]) {
        expect(repo.remoteAt(spelling)?.id, 'a', reason: spelling);
      }
      expect(repo.remoteAt('http://tix.example.com'), isNull);
    });
  });

  group('renaming', () {
    setUp(() async {
      await repo.save(
        instance: remote('i1', 'https://w.example'),
        connection: token('c1', 'i1').copyWith(label: 'Bot'),
        secret: 'tw',
      );
      await repo.save(
        instance: remote('i2', 'https://h.example'),
        connection: token('c2', 'i2'),
        secret: 'th',
      );
    });

    test('an instance takes a trimmed name and keeps the rest', () async {
      final renamed = await repo.renameInstance('i1', '  Office  ');
      expect(renamed?.name, 'Office');
      expect(repo.instance('i1')?.name, 'Office');
      expect(repo.instance('i1')?.baseUrl, 'https://w.example');
      expect(repo.instance('i2')?.name, 'i2');
      expect(repo.connectionsOf('i1').map((c) => c.id), ['c1']);
      expect(await repo.secret(repo.connection('c1')!), 'tw');
    });

    test('two instances may share a name', () async {
      await repo.renameInstance('i1', 'Work');
      await repo.renameInstance('i2', 'Work');
      expect(repo.instances().map((i) => i.name), ['Work', 'Work']);
    });

    test('an empty or too long name is refused and nothing changes', () {
      expect(() => repo.renameInstance('i1', '   '), throwsArgumentError);
      expect(
        () => repo.renameInstance('i1', 'x' * (InstanceNames.maxLength + 1)),
        throwsArgumentError,
      );
      expect(repo.instance('i1')?.name, 'i1');
    });

    test('a name at the limit is kept', () async {
      final name = 'x' * InstanceNames.maxLength;
      await repo.renameInstance('i1', name);
      expect(repo.instance('i1')?.name, name);
    });

    test('an instance no longer saved answers null', () async {
      expect(await repo.renameInstance('gone', 'Office'), isNull);
      expect(repo.instances().map((i) => i.id), ['i1', 'i2']);
    });

    test('a label is trimmed, may be cleared, and keeps the rest', () async {
      final relabelled = await repo.relabelConnection('c2', ' Home bot ');
      expect(relabelled?.label, 'Home bot');
      expect(repo.connection('c2')?.label, 'Home bot');
      await repo.relabelConnection('c1', '');
      expect(repo.connection('c1')?.label, '');
      expect(repo.connection('c1')?.handle, 'ana');
      expect(await repo.secret(repo.connection('c1')!), 'tw');
    });

    test('a too long label is refused', () {
      expect(
        () => repo.relabelConnection('c1', 'x' * (InstanceNames.maxLength + 1)),
        throwsArgumentError,
      );
      expect(repo.connection('c1')?.label, 'Bot');
    });
  });
}
