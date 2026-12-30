// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/events/invalidation.dart';
import 'package:tix_mobile/src/core/paging/paged.dart';
import 'package:tix_mobile/src/core/session/integrations.dart';
import 'package:tix_mobile/src/core/session/people.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/data/repositories/audit_repository.dart';
import 'package:tix_mobile/src/features/audit/application/activity_filter.dart';

export 'package:tix_mobile/src/core/session/integrations.dart'
    show activityFilterSupportedProvider, activityRunsSupportedProvider;
export 'package:tix_mobile/src/data/repositories/audit_repository.dart'
    show AuditQuery;
export 'package:tix_mobile/src/features/audit/application/activity_feed.dart';
export 'package:tix_mobile/src/features/audit/application/activity_filter.dart';

part 'audit.g.dart';

/// What the audit log screen is narrowed to.
@riverpod
class AuditFilter extends _$AuditFilter {
  @override
  AuditQuery build() => const AuditQuery();

  /// Narrows the log to what [edit] makes of the current query.
  void change(AuditQuery Function(AuditQuery current) edit) =>
      state = edit(state);
}

/// The audit entries matching [query], newest first, a page at a time.
@riverpod
class AuditLog extends _$AuditLog {
  @override
  Future<Paged<AuditEntry>> build(AuditQuery query) async {
    final page = await ref.watch(auditRepositoryProvider).list(query);
    return Paged(items: page.items, cursor: page.nextCursor);
  }

  /// Fetches the next page, if there is one and none is in flight.
  Future<void> loadMore() => loadNextPage(
    current: state.value,
    fetch: (cursor) =>
        ref.read(auditRepositoryProvider).list(query, cursor: cursor),
    emit: (next) => state = AsyncData(next),
    idOf: (e) => e.seq,
  );
}

/// The entry the audit log shows in detail, by its sequence number; null
/// when none is picked.
@riverpod
class AuditSelection extends _$AuditSelection {
  @override
  int? build() => null;

  /// Shows [entry] in detail.
  void show(AuditEntry entry) => state = entry.seq;

  /// Shows no entry in detail.
  void clear() => state = null;
}

/// The tenant's actors by id, to name who made a change and to pick one to
/// narrow the log to. An entry carries only the actor's id.
@riverpod
Future<Map<String, Actor>> auditActors(Ref ref) async {
  final actors = await ref.watch(peopleRepositoryProvider).actors();
  return {for (final a in actors) a.id: a};
}

/// The activity filter expression Activity shows, as the reader built it.
@riverpod
class ActivityExpression extends _$ActivityExpression {
  @override
  String build() => '';

  /// Replaces the expression with [expr].
  void set(String expr) => state = expr.trim();

  /// Replaces the expression with what [edit] makes of it.
  void edit(String Function(String current) edit) => state = edit(state).trim();
}

/// The entries matching the activity filter [filter], newest first, each
/// with tix's display words and, from a server that marks them, its runs,
/// a page at a time. Any live event may mean a new entry, so each reloads
/// the first page.
@riverpod
class ActivityFeed extends _$ActivityFeed {
  var _fold = false;

  @override
  Future<Paged<AuditEntry>> build(String filter) async {
    refreshOn(ref, const {'*'}, debounce: const Duration(seconds: 1));
    final repo = ref.watch(auditRepositoryProvider);
    _fold = await ref.watch(activityRunsSupportedProvider.future);
    final page = await repo.feed(filter, fold: _fold);
    return Paged(items: page.items, cursor: page.nextCursor);
  }

  /// Fetches the next page, if there is one and none is in flight.
  Future<void> loadMore() => loadNextPage(
    current: state.value,
    fetch: (cursor) => ref
        .read(auditRepositoryProvider)
        .feed(filter, cursor: cursor, fold: _fold),
    emit: (next) => state = AsyncData(next),
    idOf: (e) => e.seq,
  );
}

/// Which term of [filter] tix refuses, by index, asking tix about each
/// term on its own as the web does; null when none is refused alone.
@riverpod
Future<int?> activityBadTerm(Ref ref, String filter) async {
  final terms = ActivityExpr.terms(filter);
  if (terms.length == 1) return 0;
  final repo = ref.watch(auditRepositoryProvider);
  for (var i = 0; i < terms.length; i++) {
    try {
      await repo.feed(terms[i].raw, limit: 1);
    } on TixException catch (e) {
      if (e.kind == TixErrorKind.invalid || e.kind == TixErrorKind.notFound) {
        return i;
      }
      rethrow;
    }
  }
  return null;
}

/// What an activity filter can be built from, from tix.
@riverpod
Future<AuditFacets> activityFacets(Ref ref) =>
    ref.watch(auditRepositoryProvider).facets();

/// The reader's projects, to offer and to draw a project term.
@riverpod
Future<List<Project>> activityProjects(Ref ref) async {
  final repo = ref.watch(projectsRepositoryProvider);
  final out = <Project>[];
  String? cursor;
  do {
    final page = await repo.all(cursor: cursor);
    out.addAll(page.items);
    cursor = page.nextCursor;
  } while (cursor != null && cursor.isNotEmpty);
  return out;
}
