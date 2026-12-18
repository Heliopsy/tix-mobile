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
  String subject = 'x',
  String at = '2026-11-01T10:00:00Z',
}) => AuditEntry.fromJson(
  auditJson(
    seq,
    action: action,
    subjectType: type,
    actor: actor,
    taskId: task,
    subjectId: subject,
    at: at,
  ),
);

DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);

void main() {
  test('one actor on one task folds, whatever was done', () {
    final lines = foldFeed([
      e(5, task: 't1'),
      e(4, action: 'comment.create', type: 'comment', task: 't1'),
      e(3, task: 't1', actor: 'a1'),
      e(2, task: 't2', actor: 'a1'),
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
  });

  test('with no task, the same action on the same kind folds', () {
    final lines = foldFeed([
      e(3, action: 'token.create', type: 'api_token', subject: 'a'),
      e(2, action: 'token.create', type: 'api_token', subject: 'b'),
      e(1, action: 'token.revoke', type: 'api_token'),
    ], day);
    expect(lines.whereType<FeedRun>().map((r) => r.entries.length), [2, 1]);
  });

  test('a run never crosses a day', () {
    final lines = foldFeed([
      e(2, action: 'user.login', type: 'session'),
      e(1, action: 'user.login', type: 'session', at: '2026-10-30T10:00:00Z'),
    ], day);
    expect(lines.whereType<FeedDay>(), hasLength(2));
    expect(lines.whereType<FeedRun>().every((r) => !r.folded), isTrue);
  });

  test('verbs, phrases and worded actions follow tix', () {
    expect(auditVerb(e(1, action: 'token.revoke')), 'delete');
    expect(auditVerb(e(1, action: 'task.lease_expire')), 'expire');
    expect(auditVerb(e(1, action: 'webhook.ping')), 'other');
    expect(runPhraseOf(e(1, action: 'task.release')), RunPhrase.released);
    expect(
      runPhraseOf(e(1, action: 'comment.delete', type: 'comment')),
      RunPhrase.commentDeleted,
    );
    expect(
      runPhraseOf(e(1, action: 'artifact.add', type: 'artifact')),
      RunPhrase.artifactAdded,
    );
    expect(runPhraseOf(e(1, action: 'webhook.ping')), RunPhrase.changed);
    expect(
      runPhrases([e(3, action: 'comment.create', type: 'comment'), e(2), e(1)]),
      [(RunPhrase.updated, 2), (RunPhrase.commented, 1)],
    );
    expect(auditWorded('task.create'), isTrue);
    expect(auditWorded('token.revoke'), isTrue);
    expect(auditWorded('webhook.ping'), isFalse);
  });
}
