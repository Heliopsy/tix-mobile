// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/time/time_style.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_words.dart';

import '../../../helpers/fake_integrations.dart';

void main() {
  setUpAll(() => initializeDateFormatting('en'));
  final en = lookupAppLocalizations(const Locale('en'));
  final bg = lookupAppLocalizations(const Locale('bg'));
  final vocab = ActivityVocab(
    facets: AuditFacets.fromJson(FakeIntegrations.defaultFacets),
    projects: const [Project(id: 'p1', key: 'infra', name: 'Infrastructure')],
    me: const Actor(id: 'me', handle: 'ana', avatarImage: 'd1'),
  );

  AuditEntry e(
    int seq, {
    String action = 'task.update',
    String type = 'task',
    String subject = 'x',
    String ref = '',
  }) => AuditEntry.fromJson(
    auditJson(
      seq,
      action: action,
      subjectType: type,
      subjectId: subject,
      display: displayJson(
        'ana did it',
        subjectLabel: subject,
        taskRef: ref,
        verb: '',
      ),
    ),
  );

  test('a run on a task counts each kind of thing done to it', () {
    expect(
      activityRunPredicate(en, vocab, [
        e(4, action: 'comment.create', type: 'comment', ref: 'INFRA-5'),
        e(3, ref: 'INFRA-5'),
        e(2, ref: 'INFRA-5'),
        e(1, action: 'task.create', ref: 'INFRA-5'),
      ]),
      'created INFRA-5, updated it twice and commented',
    );
    expect(
      activityRunPredicate(en, vocab, [e(2, ref: 'A-1'), e(1, ref: 'A-1')]),
      'updated A-1 twice',
    );
  });

  test('a run with no task counts its records or its times', () {
    expect(
      activityRunPredicate(en, vocab, [
        for (var i = 3; i > 0; i--)
          e(i, action: 'token.create', type: 'api_token', subject: 't$i'),
      ]),
      'created 3 × API token',
    );
    expect(
      activityRunPredicate(en, vocab, [
        e(2, action: 'user.login', type: 'session'),
        e(1, action: 'user.login', type: 'session'),
      ]),
      'signed in twice',
    );
    expect(
      activityRunPredicate(en, vocab, [
        e(2, action: 'webhook.update', type: 'webhook', subject: 'hook'),
        e(1, action: 'webhook.update', type: 'webhook', subject: 'hook'),
      ]),
      'updated hook twice',
    );
    expect(
      activityRunPredicate(bg, vocab, [
        e(2, action: 'user.logout', type: 'session'),
        e(1, action: 'user.logout', type: 'session'),
      ]),
      'излезе два пъти',
    );
  });

  test('terms read as words', () {
    const style = TixTimeStyle.device;
    String value(String raw) => activityTermValue(
      en,
      style,
      vocab,
      ActivityTerm.parse(raw),
      now: DateTime.utc(2026, 11, 1, 12),
    );
    expect(value('actor:me'), 'Me');
    expect(value('actor:@raj'), 'raj');
    expect(value('project:INFRA'), 'Infrastructure');
    expect(value('kind:api_token'), 'API token');
    expect(value('kind:novel'), 'novel');
    expect(value('action:webhook.ping'), 'Webhook ping');
    expect(value('via:cli-local'), 'CLI (local)');
    expect(value('source:tui'), 'Terminal UI');
    expect(value('since:7d'), 'Last 7 days');
    expect(value('since:3d'), '3d');
    expect(value('deploy'), 'deploy');
    expect(activityTermName(en, ActivityTerm.parse('-via:ssh')), 'Channel');
    expect(activityTermName(en, ActivityTerm.parse('word')), 'Text');
    expect(vocab.actor('me')!.avatarUrl, '/api/v1/actors/me/avatar?v=d1');
    expect(avatarDigest('/api/v1/actors/me/avatar?v=d1'), 'd1');
    expect(avatarDigest(''), '');
  });

  test('the window reads as the time control names it', () {
    const style = TixTimeStyle.device;
    String label(String e) =>
        activityWindowLabel(en, style, e, now: DateTime.utc(2026, 11, 1, 12));
    expect(label(''), 'Any time');
    expect(label('since:24h'), 'Last 24 hours');
    expect(label('since:1h until:2026-01-01'), 'Custom range');
    expect(label('until:2026-01-01'), startsWith('Until '));
    expect(label('since:2026-01-01'), startsWith('Since '));
  });
}
