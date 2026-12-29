// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';

import '../../../helpers/container.dart';
import '../../../helpers/fake_integrations.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  test('the log follows the filter and pages', () async {
    final server = FakeTix()..pageSize = 1;
    FakeIntegrations(server).audit
        .addAll([auditJson(2, via: 'ssh'), auditJson(1)]);
    final c = await signedInContainer(server);
    final filter = c.listen(auditFilterProvider, (_, _) {});
    final picked = c.listen(auditSelectionProvider, (_, _) {});
    addTearDown(filter.close);
    addTearDown(picked.close);
    expect(c.read(auditFilterProvider), const AuditQuery());
    final all = auditLogProvider(const AuditQuery());
    final sub = c.listen(all, (_, _) {});
    addTearDown(sub.close);
    expect((await c.read(all.future)).items.single.seq, 2);
    await c.read(all.notifier).loadMore();
    expect(c.read(all).value!.items.map((e) => e.seq), [2, 1]);
    c
        .read(auditFilterProvider.notifier)
        .change((q) => q.copyWith(vias: {'web'}));
    final web = auditLogProvider(c.read(auditFilterProvider));
    final entry = (await c.read(web.future)).items.single;
    expect(entry.seq, 1);
    c.read(auditSelectionProvider.notifier).show(entry);
    expect(c.read(auditSelectionProvider), 1);
    c.read(auditSelectionProvider.notifier).clear();
    expect(c.read(auditSelectionProvider), isNull);
  });

  test('the feed follows the expression and pages', () async {
    final server = FakeTix()..pageSize = 1;
    FakeIntegrations(server).audit
        .addAll([auditJson(2, via: 'ssh'), auditJson(1)]);
    final c = await signedInContainer(server);
    final expr = c.listen(activityExpressionProvider, (_, _) {});
    addTearDown(expr.close);
    c.read(activityExpressionProvider.notifier).set(' via:ssh ');
    expect(c.read(activityExpressionProvider), 'via:ssh');
    c
        .read(activityExpressionProvider.notifier)
        .edit((e) => ActivityExpr.remove(e, ActivityTerm.parse('via:ssh')));
    expect(c.read(activityExpressionProvider), '');
    final all = activityFeedProvider('');
    final sub = c.listen(all, (_, _) {});
    addTearDown(sub.close);
    expect((await c.read(all.future)).items.single.seq, 2);
    await c.read(all.notifier).loadMore();
    expect(c.read(all).value!.items.map((e) => e.seq), [2, 1]);
  });

  test('the refused term is found by asking about each alone', () async {
    final server = FakeTix();
    FakeIntegrations(server).audit.add(auditJson(1));
    final c = await signedInContainer(server);
    expect(
      await c.read(activityBadTermProvider('actor:me project:nope').future),
      1,
    );
    expect(await c.read(activityBadTermProvider('bogus:x').future), 0);
    expect(
      await c.read(activityBadTermProvider('actor:me via:web').future),
      isNull,
    );
  });

  test('facets, projects and the server version', () async {
    final server = FakeTix();
    FakeIntegrations(server);
    final c = await signedInContainer(server);
    expect((await c.read(activityFacetsProvider.future)).tokens, ['ci-bot']);
    expect((await c.read(activityProjectsProvider.future)).map((p) => p.key), [
      'infra',
      'web',
    ]);
    expect(await c.read(activityFilterSupportedProvider.future), isTrue);
    server.version = 'v0.77.0';
    c.invalidate(activityFilterSupportedProvider);
    expect(await c.read(activityFilterSupportedProvider.future), isFalse);
  });

  test('a v0.79 server is asked to fold, on every page', () async {
    final server = FakeTix()
      ..pageSize = 1
      ..version = 'v0.79.0';
    FakeIntegrations(server).audit.addAll([auditJson(2), auditJson(1)]);
    final c = await signedInContainer(server);
    expect(await c.read(activityRunsSupportedProvider.future), isTrue);
    final feed = activityFeedProvider('');
    final sub = c.listen(feed, (_, _) {});
    addTearDown(sub.close);
    await c.read(feed.future);
    await c.read(feed.notifier).loadMore();
    final asked = server.requestsTo('/api/v1/audit');
    expect(asked, hasLength(greaterThanOrEqualTo(2)));
    expect(asked.every((r) => r.uri.queryParameters['fold'] == 'true'), isTrue);
    server.version = 'v0.78.1';
    c.invalidate(activityRunsSupportedProvider);
    expect(await c.read(activityRunsSupportedProvider.future), isFalse);
  });
}
