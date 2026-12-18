// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/l10n/via_label.dart';
import 'package:tix_mobile/src/core/time/time_style.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';

/// The kinds tix's web Activity groups under Work and under People and
/// access; every other kind is a setting or an integration.
const activityKindGroups = <List<String>>[
  [
    'task',
    'comment',
    'artifact',
    'project',
    'workflow',
    'field_def',
    'field',
    'tag',
    'template',
    'filter',
    'view',
  ],
  [
    'user',
    'user_invite',
    'membership',
    'actor',
    'project_access',
    'session',
    'api_token',
    'ssh_key',
    'totp',
    'sso_identity',
    'sso_provider',
    'scim',
    'scim_group',
    'pairing',
  ],
];

const _knownKinds = {
  'task',
  'comment',
  'artifact',
  'project',
  'project_access',
  'workflow',
  'user',
  'actor',
  'membership',
  'user_invite',
  'session',
  'api_token',
  'ssh_key',
  'webhook',
  'webhook_delivery',
  'tenant',
  'domain',
  'field_def',
  'tag',
  'sync_source',
};

const _knownSources = {'cli', 'api', 'web', 'tui', 'system'};

/// What Activity names terms and rows with: tix's facets, the reader's
/// projects and the reader.
class ActivityVocab {
  /// Names from [facets], [projects] and [me], any of them missing.
  const ActivityVocab({this.facets, this.projects = const [], this.me});

  /// tix's audit facets, null until read.
  final AuditFacets? facets;

  /// The reader's projects.
  final List<Project> projects;

  /// The reader.
  final Actor? me;

  /// The actor an `actor:` value names: `me`, `@handle`, a handle or an id.
  AuditActor? actor(String value) {
    final v = value.startsWith('@') ? value.substring(1) : value;
    final mine = me;
    if (mine != null && (v == 'me' || v == mine.id || v == mine.handle)) {
      return AuditActor(
        id: mine.id,
        handle: mine.handle,
        name: mine.handle.isNotEmpty ? mine.handle : mine.label,
        kind: mine.kind,
        avatarUrl: mine.avatarImage.isEmpty
            ? ''
            : '/api/v1/actors/${mine.id}/avatar?v=${mine.avatarImage}',
      );
    }
    for (final a in facets?.actors ?? const <AuditActor>[]) {
      if (a.id == v || a.handle.toLowerCase() == v.toLowerCase()) return a;
    }
    return null;
  }

  /// The project a `project:` value names, by key or id.
  Project? project(String value) {
    final v = value.toLowerCase();
    for (final p in projects) {
      if (p.key.toLowerCase() == v || p.id == value) return p;
    }
    return null;
  }

  /// A kind of record in words.
  String kind(AppLocalizations l10n, String type) {
    if (_knownKinds.contains(type)) return l10n.auditKindName(type);
    for (final k in facets?.kinds ?? const <AuditKind>[]) {
      if (k.type == type && k.label.isNotEmpty) return k.label;
    }
    return type;
  }

  /// An action in tix's words, such as "Task updated"; the action itself
  /// when tix sent no words for it, or a prefix such as `task.*`.
  String action(String value) {
    for (final a in facets?.actions ?? const <AuditAction>[]) {
      if (a.value == value && a.label.isNotEmpty) return a.label;
    }
    return value;
  }

  /// An access channel in words.
  String via(AppLocalizations l10n, String value) {
    final local = viaKindLabel(l10n, value);
    if (local != value) return local;
    for (final c in facets?.vias ?? const <AuditChoice>[]) {
      if (c.value == value && c.label.isNotEmpty) return c.label;
    }
    return value;
  }

  /// A surface in words.
  String source(AppLocalizations l10n, String value) =>
      _knownSources.contains(value) ? l10n.auditSourceName(value) : value;
}

/// The digest an actor picture's API path carries, empty for none.
String avatarDigest(String avatarUrl) {
  if (avatarUrl.isEmpty) return '';
  return Uri.tryParse(avatarUrl)?.queryParameters['v'] ?? '';
}

/// What a term selects by, in words.
String activityTermName(AppLocalizations l10n, ActivityTerm term) =>
    switch (term.key) {
      'actor' => l10n.activityKeyPerson,
      'project' => l10n.activityKeyProject,
      'task' => l10n.activityKeyTask,
      'kind' => l10n.activityKeyKind,
      'action' => l10n.activityKeyAction,
      'via' => l10n.activityKeyChannel,
      'source' => l10n.auditSource,
      'token' => l10n.activityKeyToken,
      'since' => l10n.activityKeySince,
      'until' => l10n.activityKeyUntil,
      _ => l10n.auditText,
    };

/// What a term selects, in words.
String activityTermValue(
  AppLocalizations l10n,
  TixTimeStyle style,
  ActivityVocab vocab,
  ActivityTerm term, {
  DateTime? now,
}) => switch (term.key) {
  'actor' when term.value == 'me' => l10n.activityMe,
  'actor' => vocab.actor(term.value)?.name ?? term.value,
  'project' => vocab.project(term.value)?.name ?? term.value,
  'kind' => vocab.kind(l10n, term.value),
  'action' => vocab.action(term.value),
  'via' => vocab.via(l10n, term.value),
  'source' => vocab.source(l10n, term.value),
  'since' || 'until' => activityTimeValue(l10n, style, term.value, now: now),
  _ => term.value,
};

/// A `since:` or `until:` value in words: an age, a day, or an instant in
/// the reader's zone.
String activityTimeValue(
  AppLocalizations l10n,
  TixTimeStyle style,
  String value, {
  DateTime? now,
}) {
  final at = DateTime.tryParse(value);
  if (at == null) {
    return ActivityExpr.ages.contains(value)
        ? activityAgeLabel(l10n, value)
        : value;
  }
  if (!value.contains('T')) return style.calendar(at);
  final today = activityToday(style, now ?? DateTime.now());
  if (at.isAtSameMomentAs(today)) return l10n.inboxToday;
  if (at.isAtSameMomentAs(activityWeekStart(style, now ?? DateTime.now()))) {
    return l10n.activityThisWeek;
  }
  return '${style.date(at)} ${style.clock(at)}';
}

/// The instant the reader's day began.
DateTime activityToday(TixTimeStyle style, DateTime now) =>
    style.fromWall(style.day(now)).toUtc();

/// The instant the reader's week began, on Monday.
DateTime activityWeekStart(TixTimeStyle style, DateTime now) {
  final day = style.day(now);
  return style
      .fromWall(DateTime(day.year, day.month, day.day - (day.weekday - 1)))
      .toUtc();
}

/// The time control's words for the window [expr] holds.
String activityWindowLabel(
  AppLocalizations l10n,
  TixTimeStyle style,
  String expr, {
  DateTime? now,
}) {
  final since = ActivityExpr.since(expr);
  final until = ActivityExpr.until(expr);
  if (since == null && until == null) return l10n.activityAnyTime;
  if (since != null && until != null) return l10n.activityCustomRange;
  if (since != null) {
    final words = activityTimeValue(l10n, style, since, now: now);
    return ActivityExpr.ages.contains(since) ||
            words == l10n.inboxToday ||
            words == l10n.activityThisWeek
        ? words
        : l10n.activitySince(words);
  }
  return l10n.activityUntil(activityTimeValue(l10n, style, until!, now: now));
}

/// What a run of entries did, without the actor: "updated INFRA-5 6 times
/// and commented 6 times", "created 25 API tokens", as tix's `RunSentence`.
/// [run] is newest first.
String activityRunPredicate(
  AppLocalizations l10n,
  ActivityVocab vocab,
  List<AuditEntry> run,
) {
  String times(int n) => n == 1 ? '' : ' ${l10n.activityRunTimes(n)}';
  final first = run.last;
  final ref = first.display?.task?.ref ?? '';
  if (ref.isNotEmpty) {
    final parts = [
      for (final (i, (phrase, n)) in runPhrases(run).indexed)
        (i == 0
                ? l10n.activityRunLead(phrase.name, ref)
                : l10n.activityRunBare(phrase.name)) +
            times(n),
    ];
    if (parts.length == 1) return parts.single;
    return l10n.activityRunList(
      parts.sublist(0, parts.length - 1).join(', '),
      parts.last,
    );
  }
  switch (first.action) {
    case 'user.login':
      return l10n.activityRunSignedIn(run.length);
    case 'user.logout':
      return l10n.activityRunSignedOut(run.length);
  }
  final verb = l10n.activityRunVerb(auditVerb(first));
  if (run.every((e) => e.subjectId == first.subjectId)) {
    final label = first.display?.subjectLabel ?? '';
    return '$verb ${label.isEmpty ? first.subjectId : label}'
        '${times(run.length)}';
  }
  return l10n.activityRunMany(
    verb,
    run.length,
    vocab.kind(l10n, first.subjectType),
  );
}

/// A `since:` age the time control offers, in words: "Last 7 days".
String activityAgeLabel(AppLocalizations l10n, String age) =>
    l10n.activityLast(switch (age) {
      '1h' => 'hour',
      '24h' => 'day',
      '7d' => 'week',
      '30d' => 'month',
      _ => age,
    });
