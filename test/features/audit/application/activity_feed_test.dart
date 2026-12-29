// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/features/audit/application/activity_feed.dart';

import '../../../helpers/fake_integrations.dart';

AuditEntry e(
  int seq, {
  String action = 'task.update',
  String type = 'task',
  String actor = 'me',
  String task = '',
  String at = '2026-11-01T10:00:00Z',
  Map<String, Object?>? run,
}) => AuditEntry.fromJson(
  auditJson(
    seq,
    action: action,
    subjectType: type,
    actor: actor,
    taskId: task,
    at: at,
    display: displayJson('ana did $seq', run: run),
  ),
);

DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);

void main() {
  test('entries of one server run fold, whatever was done', () {
    final run = runJson(4, 5, 'ana updated INFRA-5 and commented');
    final lines = foldFeed([
      e(5, task: 't1', run: run),
      e(4, action: 'comment.create', type: 'comment', task: 't1', run: run),
      e(3, task: 't1', actor: 'a1'),
      e(2, task: 't1', actor: 'a1'),
    ], day);
    expect(lines.first, isA<FeedDay>());
    final runs = lines.whereType<FeedRun>().toList();
    expect(runs.map((r) => r.entries.map((x) => x.seq).toList()), [
      [5, 4],
      [3],
      [2],
    ]);
    expect(runs.first.folded, isTrue);
    expect(runs.first.latest.seq, 5);
    expect(runs.first.summary, 'ana updated INFRA-5 and commented');
    expect(runs.first.count, 2);
    expect(runs[1].summary, '');
  });

  test('adjacent runs stay apart by their first entry', () {
    final lines = foldFeed([
      e(4, run: runJson(3, 4, 'second')),
      e(3, run: runJson(3, 4, 'second')),
      e(2, run: runJson(1, 2, 'first')),
      e(1, run: runJson(1, 2, 'first')),
    ], day);
    expect(lines.whereType<FeedRun>().map((r) => r.summary), [
      'second',
      'first',
    ]);
  });

  test('without runs from the server every entry stands alone', () {
    final lines = foldFeed([
      e(3, task: 't1'),
      e(2, task: 't1'),
      e(1, action: 'token.create', type: 'api_token'),
    ], day);
    expect(lines.whereType<FeedRun>().map((r) => r.entries.length), [1, 1, 1]);
  });

  test("the count is tix's when the run outgrows the page", () {
    final run = runJson(1, 140, 'ana created 140 API tokens');
    final lines = foldFeed([e(140, run: run), e(139, run: run)], day);
    expect(lines.whereType<FeedRun>().single.count, 140);
  });

  test('a run never crosses a day', () {
    final run = runJson(1, 2, 'ana signed in twice');
    final lines = foldFeed([
      e(2, action: 'user.login', type: 'session', run: run),
      e(
        1,
        action: 'user.login',
        type: 'session',
        at: '2026-10-30T10:00:00Z',
        run: run,
      ),
    ], day);
    expect(lines.whereType<FeedDay>(), hasLength(2));
    expect(lines.whereType<FeedRun>().every((r) => !r.folded), isTrue);
  });

  test('worded actions follow tix', () {
    expect(auditWorded('task.create'), isTrue);
    expect(auditWorded('token.revoke'), isTrue);
    expect(auditWorded('webhook.ping'), isFalse);
  });
}
