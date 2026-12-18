// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart' show RequestOptions;
import 'package:flutter/services.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/features/audit/presentation/audit_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_integrations.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;
  late FakeIntegrations fake;

  setUp(() {
    server = FakeTix()..version = 'v0.77.0';
    fake = FakeIntegrations(server);
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = phone,
    bool settle = true,
  }) {
    final stores = signedInStores();
    return pumpScreen(
      tester,
      const AuditScreen(),
      size: size,
      settle: settle,
      overrides: fakeOverrides(
        server,
        settings: stores.settings,
        secrets: stores.secrets,
      ),
    );
  }

  List<String> clipboard(WidgetTester tester) {
    final copied = <String>[];
    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return copied;
  }

  const pretty = JsonEncoder.withIndent('  ');

  RequestOptions lastAudit() => server.requestsTo('/api/v1/audit').last;

  void seed() => fake.audit.addAll([
    auditJson(
      3,
      action: 'task.update',
      via: 'api',
      token: 'ci-bot',
      before: {'title': 'Old title'},
      after: {'title': 'New title'},
    ),
    auditJson(2, via: 'ssh', source: 'tui'),
  ]);

  for (final MapEntry(key: width, value: size) in widths.entries) {
    group(width, () {
      testWidgets('loading, then data', (tester) async {
        seed();
        server.gate = Completer<void>();
        await pump(tester, size: size, settle: false);
        expect(find.byType(SkeletonList), findsOneWidget);
        server.gate!.complete();
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('audit.3')), findsOneWidget);
        expect(find.byKey(const Key('audit.2')), findsOneWidget);
        expect(
          find.descendant(
            of: find.byKey(const Key('audit.3')),
            matching: find.textContaining('via token ci-bot'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('empty', (tester) async {
        await pump(tester, size: size);
        expect(find.text('Nothing recorded yet.'), findsOneWidget);
      });

      testWidgets('error', (tester) async {
        server.override = FakeResponse(403, envelope('forbidden', 'no'));
        await pump(tester, size: size);
        expect(
          find.text('Your role, or this token, does not allow that here.'),
          findsOneWidget,
        );
      });

      testWidgets('an entry opens its detail with via and values', (
        tester,
      ) async {
        seed();
        await pump(tester, size: size);
        await tester.tap(find.byKey(const Key('audit.3')));
        await tester.pumpAndSettle();
        final detail = find.byKey(const Key('audit.detail.3'));
        expect(
          find.descendant(of: detail, matching: find.text('ci-bot')),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: detail,
            matching: find.textContaining('New title'),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(
            of: detail,
            matching: find.textContaining('Old title'),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Copy JSON copies the entry as tix sent it', (tester) async {
        final copied = clipboard(tester);
        fake.audit.add({...auditJson(2, via: 'ssh'), 'novel': 1});
        await pump(tester, size: size);
        await tester.tap(find.byKey(const Key('audit.2')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('audit.copyJson')));
        await tester.pumpAndSettle();
        expect(copied, [
          pretty.convert({...auditJson(2, via: 'ssh'), 'novel': 1}),
        ]);
        expect(copied.single, contains('\n  "seq": 2,'));
        expect(
          find.descendant(
            of: find.byType(SnackBar),
            matching: find.text('JSON copied.'),
          ),
          findsOneWidget,
        );
      });
    });
  }

  testWidgets('a long press on a row copies its JSON', (tester) async {
    final copied = clipboard(tester);
    seed();
    await pump(tester);
    await tester.longPress(find.byKey(const Key('audit.2')));
    await tester.pumpAndSettle();
    expect(copied, [pretty.convert(auditJson(2, via: 'ssh', source: 'tui'))]);
    expect(find.byKey(const Key('audit.detail.2')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(SnackBar),
        matching: find.text('JSON copied.'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('channel chips narrow the log', (tester) async {
    seed();
    await pump(tester);
    expect(
      find.descendant(
        of: find.byKey(const Key('audit.via.cli-local')),
        matching: find.text('CLI (local)'),
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byKey(const Key('audit.via.ssh')));
    await tester.tap(find.byKey(const Key('audit.via.ssh')));
    await tester.pumpAndSettle();
    expect(lastAudit().uri.queryParametersAll['via'], ['ssh']);
    expect(find.byKey(const Key('audit.3')), findsNothing);
    expect(find.byKey(const Key('audit.2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('audit.clear')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('audit.3')), findsOneWidget);
  });

  testWidgets('search and more filters reach the server', (tester) async {
    seed();
    await pump(tester, size: desktop);
    await tester.enterText(find.byKey(const Key('audit.text')), 'update');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(lastAudit().uri.queryParameters['text'], 'update');
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.source.cli')));
    await tester.tap(find.byKey(const Key('audit.source.cli')));
    await tester.ensureVisible(find.byKey(const Key('audit.token')));
    await tester.enterText(find.byKey(const Key('audit.token')), 'ci-bot');
    await tester.ensureVisible(find.byKey(const Key('audit.action')));
    await tester.enterText(
      find.byKey(const Key('audit.action')),
      'task.update',
    );
    await tester.ensureVisible(find.byKey(const Key('audit.apply')));
    await tester.tap(find.byKey(const Key('audit.apply')));
    await tester.pumpAndSettle();
    final q = lastAudit().uri.queryParametersAll;
    expect(q['source'], ['cli']);
    expect(q['token'], ['ci-bot']);
    expect(q['action'], ['task.update']);
    expect(q['text'], ['update']);
    expect(find.text('More filters (3)'), findsOneWidget);
    expect(find.text('No entries match.'), findsOneWidget);
  });

  testWidgets('a row says what happened, by whom, to which record', (
    tester,
  ) async {
    fake.audit.add(
      auditJson(
        3,
        action: 'task.update',
        subjectId: '01JBQ4ZK8F3T9W2E5R7Y6U1I0P',
        after: {'ref': 'infra-7', 'title': 'New title'},
      ),
    );
    fake.audit.add(auditJson(2, action: 'retention.update', actor: 'a1'));
    await pump(tester);
    final row = find.byKey(const Key('audit.3'));
    expect(
      find.descendant(of: row, matching: find.text('Task updated')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: row,
        matching: find.textContaining('ana · Task infra-7'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.textContaining('01JBQ4ZK')),
      findsNothing,
    );
    final other = find.byKey(const Key('audit.2'));
    expect(
      find.descendant(of: other, matching: find.text('retention.update')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: other, matching: find.textContaining('Raj · ')),
      findsOneWidget,
    );
  });

  testWidgets('a picked day stays put across applies', (tester) async {
    seed();
    await pump(tester, size: desktop);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.until')));
    await tester.tap(find.byKey(const Key('audit.until')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.apply')));
    await tester.tap(find.byKey(const Key('audit.apply')));
    await tester.pumpAndSettle();
    final now = DateTime.now();
    final end = DateTime(
      now.year,
      now.month,
      now.day + 1,
    ).toUtc().subtract(const Duration(milliseconds: 1));
    expect(lastAudit().uri.queryParameters['until'], end.toIso8601String());
    expect(find.byKey(const Key('audit.active.until')), findsOneWidget);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.token')));
    await tester.enterText(find.byKey(const Key('audit.token')), 'ci-bot');
    await tester.ensureVisible(find.byKey(const Key('audit.apply')));
    await tester.tap(find.byKey(const Key('audit.apply')));
    await tester.pumpAndSettle();
    final q = lastAudit().uri.queryParameters;
    expect(q['token'], 'ci-bot');
    expect(q['until'], end.toIso8601String());
  });

  testWidgets('a kind narrows the log and its chip drops it', (tester) async {
    seed();
    fake.audit.add(
      auditJson(1, action: 'project.create', subjectType: 'project'),
    );
    await pump(tester, size: desktop);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.kind.project')));
    await tester.tap(find.byKey(const Key('audit.kind.project')));
    await tester.ensureVisible(find.byKey(const Key('audit.apply')));
    await tester.tap(find.byKey(const Key('audit.apply')));
    await tester.pumpAndSettle();
    expect(lastAudit().uri.queryParameters['subject_type'], 'project');
    expect(find.byKey(const Key('audit.1')), findsOneWidget);
    expect(find.byKey(const Key('audit.3')), findsNothing);
    final chip = find.byKey(const Key('audit.active.kind'));
    expect(
      find.descendant(of: chip, matching: find.text('Kind of record: Project')),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: chip, matching: find.byIcon(Icons.close)),
    );
    await tester.pumpAndSettle();
    expect(lastAudit().uri.queryParameters['subject_type'], isNull);
    expect(find.byKey(const Key('audit.3')), findsOneWidget);
    expect(chip, findsNothing);
  });

  testWidgets("the actor is picked from the tenant's people", (tester) async {
    seed();
    fake.audit.add(auditJson(1, actor: 'a1'));
    await pump(tester, size: desktop);
    await tester.tap(find.byKey(const Key('audit.more')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.actor')));
    await tester.tap(find.byKey(const Key('audit.actor')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Raj (@raj)').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('audit.apply')));
    await tester.tap(find.byKey(const Key('audit.apply')));
    await tester.pumpAndSettle();
    expect(lastAudit().uri.queryParametersAll['actor_id'], ['a1']);
    expect(find.byKey(const Key('audit.1')), findsOneWidget);
    expect(find.byKey(const Key('audit.3')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('audit.active.actor')),
        matching: find.text('Actor: Raj'),
      ),
      findsOneWidget,
    );
  });
}
