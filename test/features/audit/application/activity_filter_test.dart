// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/features/audit/application/activity_filter.dart';

void main() {
  ActivityTerm t(String raw) => ActivityTerm.parse(raw);

  test('terms split as tix tokenizes, quotes and negation kept', () {
    final terms = ActivityExpr.terms(
      'actor:me  -kind:session token:"ci bot" "two words" deploy type:task.*',
    );
    expect(terms.map((x) => x.raw), [
      'actor:me',
      '-kind:session',
      'token:"ci bot"',
      '"two words"',
      'deploy',
      'type:task.*',
    ]);
    expect(terms[1].negated, isTrue);
    expect(terms[1].key, 'kind');
    expect(terms[2].value, 'ci bot');
    expect(terms[3].key, '');
    expect(terms[3].value, 'two words');
    expect(terms[5].key, 'action');
    expect(ActivityExpr.terms('  '), isEmpty);
    expect(ActivityExpr.terms('text:"open').single.value, 'open');
  });

  test('a term is the same however it is spelled', () {
    expect(t('Project:INFRA'), t('project:infra'));
    expect(t('q:deploy'), t('deploy'));
    expect(t('-via:sync'), isNot(t('via:sync')));
    expect(t('via:sync').flipped, t('-via:sync'));
    expect(t('-via:sync').positive, t('via:sync'));
    expect(t('since:7d').flipped.negated, isFalse);
    expect(ActivityTerm.of('token', 'ci bot').raw, 'token:"ci bot"');
  });

  test('add replaces the opposite, toggle and remove', () {
    var e = ActivityExpr.add('', t('via:sync'));
    expect(e, 'via:sync');
    expect(ActivityExpr.add(e, t('via:sync')), e);
    e = ActivityExpr.add(e, t('-via:sync'));
    expect(e, '-via:sync');
    e = ActivityExpr.toggle(e, t('actor:me'));
    expect(e, '-via:sync actor:me');
    e = ActivityExpr.toggle(e, t('actor:me'));
    expect(e, '-via:sync');
    expect(ActivityExpr.flip('a:b kind:task', 1), 'a:b -kind:task');
    expect(ActivityExpr.flip('since:7d', 0), 'since:7d');
    expect(
      ActivityExpr.remove('kind:task actor:me', t('kind:task')),
      'actor:me',
    );
  });

  test('the window replaces every time term', () {
    const e = 'actor:me since:1h until:2026-01-01';
    expect(ActivityExpr.window(e, since: '7d'), 'actor:me since:7d');
    expect(ActivityExpr.window(e), 'actor:me');
    expect(ActivityExpr.since(e), '1h');
    expect(ActivityExpr.until(e), '2026-01-01');
    expect(ActivityExpr.since('actor:me'), isNull);
  });

  test('People only is three exclusions, on only when all are there', () {
    final on = ActivityExpr.togglePeopleOnly('actor:me');
    expect(on, 'actor:me -via:system -via:sync -via:import');
    expect(ActivityExpr.hasPeopleOnly(on), isTrue);
    expect(ActivityExpr.hasPeopleOnly('-via:system -via:sync'), isFalse);
    expect(ActivityExpr.togglePeopleOnly(on), 'actor:me');
  });

  test('the narrowest term is ranked as tix ranks it', () {
    expect(ActivityExpr.narrowest(''), isNull);
    expect(
      ActivityExpr.narrowest('via:web task:A-1 kind:task')!.raw,
      'task:A-1',
    );
    expect(ActivityExpr.narrowest('via:web kind:task')!.raw, 'kind:task');
  });

  test('an instant is RFC 3339 in UTC, whole seconds', () {
    expect(
      ActivityExpr.instant(DateTime.utc(2026, 3, 4, 5, 6, 7, 800)),
      '2026-03-04T05:06:07Z',
    );
  });
}
