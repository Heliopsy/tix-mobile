// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/features/audit/presentation/audit_screen.dart';
import 'package:tix_mobile/src/features/audit/presentation/legacy_audit_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_integrations.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;
  late FakeIntegrations fake;

  setUp(() {
    server = FakeTix();
    fake = FakeIntegrations(server);
  });

  Future<ProviderContainer> pump(
    WidgetTester tester, {
    Size size = phone,
    bool settle = true,
    String? filter,
    String from = '',
  }) {
    final stores = signedInStores();
    return pumpScreen(
      tester,
      AuditScreen(filter: filter, from: from),
      size: size,
      settle: settle,
      overrides: fakeOverrides(
        server,
        settings: stores.settings,
        secrets: stores.secrets,
      ),
    );
  }

  RequestOptions lastFeed() => server
      .requestsTo('/api/v1/audit')
      .lastWhere((r) => r.uri.queryParameters['display'] == 'true');

  String? lastFilter() => lastFeed().uri.queryParameters['filter'];

  Finder pill(int i) => find.byKey(Key('activity.pill.$i'));

  void seed({bool runs = true}) => fake.audit.addAll([
    auditJson(
      5,
      action: 'task.update',
      taskId: 't5',
      display: displayJson(
        'ana updated INFRA-5',
        subjectLabel: 'INFRA-5',
        taskRef: 'INFRA-5',
        taskId: 't5',
        projectKey: 'infra',
        verb: 'update',
        run: runs
            ? runJson(4, 5, 'ana commented on INFRA-5 and updated it')
            : null,
      ),
    ),
    auditJson(
      4,
      action: 'comment.create',
      subjectType: 'comment',
      taskId: 't5',
      display: displayJson(
        'ana commented on INFRA-5',
        subjectLabel: 'a comment on INFRA-5',
        taskRef: 'INFRA-5',
        taskId: 't5',
        projectKey: 'infra',
        run: runs
            ? runJson(4, 5, 'ana commented on INFRA-5 and updated it')
            : null,
      ),
    ),
    auditJson(
      3,
      action: 'webhook.ping',
      subjectType: 'webhook',
      actor: 'a1',
      via: 'ssh',
      display: displayJson(
        'raj changed a webhook',
        actorId: 'a1',
        actorName: 'raj',
        subjectLabel: 'a webhook',
        verb: 'other',
      ),
    ),
  ]);

  for (final MapEntry(key: width, value: size) in widths.entries) {
    group(width, () {
      testWidgets('loading, then data folded under a day', (tester) async {
        seed();
        server.gate = Completer<void>();
        await pump(tester, size: size, settle: false);
        expect(find.byType(SkeletonList), findsWidgets);
        server.gate!.complete();
        await tester.pumpAndSettle();
        expect(find.text('TODAY'), findsOneWidget);
        expect(find.byKey(const Key('audit.5')), findsOneWidget);
        expect(find.byKey(const Key('audit.4')), findsNothing);
        expect(find.byKey(const Key('audit.3')), findsOneWidget);
        expect(lastFeed().uri.queryParameters['filter'], isNull);
        expect(lastFeed().uri.queryParameters['fold'], 'true');
        final run = find.byKey(const Key('audit.5'));
        expect(
          find.descendant(
            of: run,
            matching: find.textContaining(
              'commented on INFRA-5 and updated it',
              findRichText: true,
            ),
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('audit.run.5')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('audit.entry.4')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('audit.3')),
            matching: find.text('Webhook ping'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('empty', (tester) async {
        await pump(tester, size: size);
        expect(find.text('Nothing recorded yet.'), findsOneWidget);
      });

      testWidgets('error', (tester) async {
        fake.audit.add(auditJson(1));
        await pump(tester, size: size);
        server.override = FakeResponse(403, envelope('forbidden', 'no'));
        await tester.enterText(find.byKey(const Key('audit.text')), 'via:x');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(
          find.text('Your role, or this token, does not allow that here.'),
          findsOneWidget,
        );
      });

      testWidgets('an entry opens its detail', (tester) async {
        seed();
        await pump(tester, size: size);
        await tester.tapAt(
          tester.getBottomRight(find.byKey(const Key('audit.3'))) -
              const Offset(4, 4),
        );
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('audit.detail.3')), findsOneWidget);
        expect(find.byKey(const Key('audit.copyJson')), findsOneWidget);
      });
    });
  }

  testWidgets('a filter from the address shows as pills and is sent', (
    tester,
  ) async {
    seed();
    await pump(tester, filter: 'actor:@raj -via:sync');
    expect(lastFilter(), 'actor:@raj -via:sync');
    expect(
      find.descendant(of: pill(0), matching: find.text('raj')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pill(1), matching: find.text('not')),
      findsOneWidget,
    );
    await tester.tap(find.descendant(of: pill(1), matching: find.text('Sync')));
    await tester.pumpAndSettle();
    expect(lastFilter(), 'actor:@raj via:sync');
    await tester.tap(
      find.descendant(of: pill(0), matching: find.byIcon(Icons.close)),
    );
    await tester.pumpAndSettle();
    expect(lastFilter(), 'via:sync');
    await tester.tap(find.byKey(const Key('audit.clear')));
    await tester.pumpAndSettle();
    expect(lastFilter(), isNull);
  });

  testWidgets('typing an expression applies it on Enter', (tester) async {
    seed();
    await pump(tester);
    await tester.enterText(find.byKey(const Key('audit.text')), 'kind:task');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(lastFilter(), 'kind:task');
    expect(pill(0), findsOneWidget);
  });

  testWidgets('quick filters switch their exact terms', (tester) async {
    seed();
    await pump(tester, from: 'infra');
    await tester.ensureVisible(find.byKey(const Key('activity.preset.mine')));
    await tester.tap(find.byKey(const Key('activity.preset.mine')));
    await tester.pumpAndSettle();
    expect(lastFilter(), 'actor:me');
    await tester.ensureVisible(find.byKey(const Key('activity.preset.people')));
    await tester.tap(find.byKey(const Key('activity.preset.people')));
    await tester.pumpAndSettle();
    expect(lastFilter(), 'actor:me -via:system -via:sync -via:import');
    await tester.ensureVisible(find.byKey(const Key('activity.preset.today')));
    await tester.tap(find.byKey(const Key('activity.preset.today')));
    await tester.pumpAndSettle();
    expect(lastFilter(), contains('since:2026-11-01T00:00:00Z'));
    await tester.ensureVisible(find.byKey(const Key('activity.preset.week')));
    await tester.tap(find.byKey(const Key('activity.preset.week')));
    await tester.pumpAndSettle();
    expect(lastFilter(), contains('since:2026-10-26T00:00:00Z'));
    expect(lastFilter(), isNot(contains('2026-11-01')));
    await tester.ensureVisible(
      find.byKey(const Key('activity.preset.project')),
    );
    await tester.tap(find.byKey(const Key('activity.preset.project')));
    await tester.pumpAndSettle();
    expect(lastFilter(), endsWith('project:infra'));
  });

  testWidgets('the time control replaces the window', (tester) async {
    seed();
    await pump(tester, filter: 'since:1h');
    await tester.tap(find.byKey(const Key('activity.time')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity.time.7d')));
    await tester.pumpAndSettle();
    expect(lastFilter(), 'since:7d');
    expect(find.text('Last 7 days'), findsWidgets);
    await tester.tap(find.byKey(const Key('activity.time')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity.time.any')));
    await tester.pumpAndSettle();
    expect(lastFilter(), isNull);
  });

  testWidgets('Add filter adds and excludes from the facets', (tester) async {
    seed();
    await pump(tester);
    await tester.tap(find.byKey(const Key('activity.add')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('activity.add.search')),
      'sign-in',
    );
    await tester.pumpAndSettle();
    final session = find.byKey(const Key('activity.option.kind:session'));
    expect(session, findsOneWidget);
    expect(find.byKey(const Key('activity.option.kind:task')), findsNothing);
    await tester.tap(
      find.descendant(of: session, matching: find.byIcon(Icons.block)),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('activity.add.search')), 'raj');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity.option.actor:@raj')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('activity.add.done')));
    await tester.pumpAndSettle();
    expect(lastFilter(), '-kind:session actor:@raj');
  });

  testWidgets('a row narrows the feed to its kind and channel', (tester) async {
    seed();
    await pump(tester);
    final row = find.byKey(const Key('audit.3'));
    await tester.tap(
      find.descendant(of: row, matching: find.text('Webhooks')).first,
    );
    await tester.pumpAndSettle();
    expect(lastFilter(), 'kind:webhook');
    await tester.longPress(
      find.descendant(
        of: find.byKey(const Key('audit.3')),
        matching: find.textContaining('SSH'),
      ),
    );
    await tester.pumpAndSettle();
    expect(lastFilter(), 'kind:webhook -via:ssh');
  });

  testWidgets('a refused term is named and marked', (tester) async {
    seed();
    await pump(tester, filter: 'actor:me project:nope');
    expect(find.byKey(const Key('filter.error')), findsOneWidget);
    expect(find.textContaining('project "nope" not found'), findsOneWidget);
    expect(
      find.descendant(of: pill(1), matching: find.byIcon(Icons.error_outline)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: pill(0), matching: find.byIcon(Icons.error_outline)),
      findsNothing,
    );
  });

  testWidgets('no match offers to drop the narrowest term', (tester) async {
    seed();
    await pump(tester, filter: 'via:web task:NONE-1');
    expect(find.text('No entries match.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('activity.widen')));
    await tester.pumpAndSettle();
    expect(lastFilter(), 'via:web');
  });

  testWidgets('a v0.78 server is not asked to fold and rows stand alone', (
    tester,
  ) async {
    server.version = 'v0.78.0';
    seed(runs: false);
    await pump(tester);
    expect(lastFeed().uri.queryParameters.containsKey('fold'), isFalse);
    expect(find.byKey(const Key('audit.5')), findsOneWidget);
    expect(find.byKey(const Key('audit.4')), findsOneWidget);
    expect(find.byKey(const Key('audit.run.5')), findsNothing);
  });

  testWidgets('an older server keeps the previous screen', (tester) async {
    server.version = 'v0.77.0';
    seed();
    await pump(tester);
    expect(find.byType(LegacyAuditScreen), findsOneWidget);
    expect(
      server
          .requestsTo('/api/v1/audit')
          .any((r) => r.uri.queryParameters.containsKey('filter')),
      isFalse,
    );
  });
}
