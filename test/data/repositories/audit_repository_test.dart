// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/models/wire.dart';
import 'package:tix_mobile/src/data/repositories/audit_repository.dart';

import '../../helpers/fake_integrations.dart';
import '../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;
  late FakeIntegrations fake;
  late AuditRepository repo;

  setUp(() {
    server = FakeTix();
    fake = FakeIntegrations(server);
    repo = AuditRepository(
      server.factory('https://tix.example', const BearerCredential('tok')),
    );
    fake.audit.addAll([
      auditJson(3, action: 'task.update', via: 'api', token: 'ci'),
      auditJson(2, via: 'ssh', source: 'tui'),
      auditJson(1, actor: 'a1'),
    ]);
  });

  test('an empty query asks for everything, newest first', () async {
    final page = await repo.list(const AuditQuery());
    expect(page.items.map((e) => e.seq), [3, 2, 1]);
    expect(server.requests.last.uri.queryParametersAll, {
      'limit': ['50'],
      'sort': ['seq'],
      'direction': ['desc'],
    });
  });

  test(
    'each entry keeps the object tix sent, nothing added or dropped',
    () async {
      fake.audit.insert(0, {...auditJson(4, via: 'ssh'), 'novel': true});
      final page = await repo.list(const AuditQuery());
      final first = page.items.first;
      expect(wireJson(first), {...auditJson(4, via: 'ssh'), 'novel': true});
      expect((wireJson(first)!['via']! as Map).keys, ['kind']);
      expect(wireJson(page.items.last), auditJson(1, actor: 'a1'));
    },
  );

  test('every filter reaches the server', () async {
    final since = DateTime(2026, 10, 3, 15);
    final until = DateTime(2026, 11, 4);
    await repo.list(
      AuditQuery(
        text: ' login ',
        actorId: 'a1',
        action: 'task.update',
        token: 'ci',
        vias: const {'api', 'ssh'},
        sources: const {Source.cli},
        subjectType: 'project',
        since: since,
        until: until,
      ),
    );
    final q = server.requests.last.uri.queryParametersAll;
    expect(q['text'], ['login']);
    expect(q['actor_id'], ['a1']);
    expect(q['action'], ['task.update']);
    expect(q['token'], ['ci']);
    expect(q['via'], unorderedEquals(['api', 'ssh']));
    expect(q['source'], ['cli']);
    expect(q['subject_type'], ['project']);
    expect(q['since'], [DateTime(2026, 10, 3).toUtc().toIso8601String()]);
    expect(q['until'], [
      DateTime(
        2026,
        11,
        5,
      ).toUtc().subtract(const Duration(milliseconds: 1)).toIso8601String(),
    ]);
  });

  test('a day window covers whole local days', () {
    final q = AuditQuery(
      since: DateTime(2026, 3, 29, 23, 59),
      until: DateTime(2026, 3, 29),
    );
    expect(q.sinceAt, DateTime(2026, 3, 29).toUtc());
    expect(q.sinceAt!.isUtc, isTrue);
    expect(
      q.untilAt,
      DateTime(2026, 3, 30).toUtc().subtract(const Duration(milliseconds: 1)),
    );
    expect(q.copyWith(token: 'x').untilAt, q.untilAt);
    expect(const AuditQuery().sinceAt, isNull);
    expect(const AuditQuery().untilAt, isNull);
    expect(const AuditQuery(subjectType: 'task').isEmpty, isFalse);
  });

  test('filters narrow and the cursor pages', () async {
    expect(
      (await repo.list(const AuditQuery(vias: {'ssh'}))).items.single.seq,
      2,
    );
    server.pageSize = 2;
    final first = await repo.list(const AuditQuery());
    final next = await repo.list(const AuditQuery(), cursor: first.nextCursor);
    expect(next.items.single.seq, 1);
  });

  test('queries compare by value', () {
    expect(
      const AuditQuery(vias: {'a', 'b'}),
      const AuditQuery(vias: {'b', 'a'}),
    );
    expect(const AuditQuery().isEmpty, isTrue);
    expect(const AuditQuery(token: 'x').isEmpty, isFalse);
    final q = const AuditQuery().copyWith(since: () => DateTime.utc(2026));
    expect(q.copyWith(since: () => null).since, isNull);
    expect(q.copyWith(text: 'x').since, DateTime.utc(2026));
  });

  test('the feed sends the expression whole with display', () async {
    await repo.feed(' actor:me -via:sync ');
    expect(server.requests.last.uri.queryParametersAll, {
      'limit': ['50'],
      'sort': ['seq'],
      'direction': ['desc'],
      'filter': ['actor:me -via:sync'],
      'display': ['true'],
    });
    final page = await repo.feed('via:ssh');
    expect(page.items.single.seq, 2);
    expect(
      wireJson(page.items.single),
      auditJson(2, via: 'ssh', source: 'tui'),
    );
    await repo.feed('', limit: 1);
    expect(server.requests.last.uri.queryParameters['filter'], isNull);
    expect(server.requests.last.uri.queryParameters['limit'], '1');
  });

  test('facets are read as tix lists them', () async {
    final facets = await repo.facets();
    expect(facets.kinds.first.type, 'task');
    expect(facets.tokens, ['ci-bot']);
    expect(facets.actors.map((a) => a.handle), ['ana', 'raj']);
  });
}
