// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';

/// One line of the Activity feed: a day's heading or a row.
@immutable
sealed class FeedLine {
  const FeedLine();
}

/// The heading over a day's rows.
final class FeedDay extends FeedLine {
  /// The heading of [day], a plain local date.
  const FeedDay(this.day);

  /// Midnight of the day, in the reader's zone, as a plain date.
  final DateTime day;
}

/// A row: one entry, or a run of entries one actor made back to back,
/// newest first.
final class FeedRun extends FeedLine {
  /// A row of [entries], newest first.
  const FeedRun(this.entries);

  /// The entries, newest first; never empty.
  final List<AuditEntry> entries;

  /// The newest entry, which names the row.
  AuditEntry get latest => entries.first;

  /// Whether it stands for more than one entry.
  bool get folded => entries.length > 1;
}

/// The task an entry is about or hangs off, by id; empty for none.
String entryTask(AuditEntry e) =>
    e.taskId.isNotEmpty ? e.taskId : (e.display?.task?.id ?? '');

/// Whether [b] continues the run [a] is in, as tix's `Page.SameRun`: the
/// same actor, and either the same task, or no task and the same action on
/// the same kind of record.
bool sameRun(AuditEntry a, AuditEntry b) {
  if (a.actorId != b.actorId) return false;
  final ta = entryTask(a);
  final tb = entryTask(b);
  if (ta.isNotEmpty || tb.isNotEmpty) return ta == tb;
  return a.action == b.action && a.subjectType == b.subjectType;
}

/// [items], newest first, as day headings and rows, with back-to-back
/// entries of one run folded into one row. [dayOf] gives the reader's
/// calendar day of an instant; a run never crosses a heading.
List<FeedLine> foldFeed(
  List<AuditEntry> items,
  DateTime Function(DateTime at) dayOf,
) {
  final out = <FeedLine>[];
  DateTime? day;
  List<AuditEntry>? run;
  void close() {
    if (run != null) out.add(FeedRun(List.unmodifiable(run!)));
    run = null;
  }

  for (final e in items) {
    final at = e.occurredAt;
    final d = at == null ? day : dayOf(at);
    if (d != null && d != day) {
      close();
      day = d;
      out.add(FeedDay(d));
    }
    final current = run;
    if (current != null && sameRun(current.last, e)) {
      current.add(e);
    } else {
      close();
      run = [e];
    }
  }
  close();
  return out;
}

/// What an action does, as tix's `activity.Verb` sorts it: create, delete,
/// update, expire or other.
String auditVerb(AuditEntry e) {
  final told = e.display?.verb ?? '';
  if (told.isNotEmpty) return told;
  final cut = e.action.indexOf('.');
  final verb = cut < 0 ? e.action : e.action.substring(cut + 1);
  bool any(List<String> p) => p.any(verb.startsWith);
  if (any(['creat', 'add', 'restor', 'import'])) return 'create';
  if (any(['delet', 'remov', 'revok', 'prun', 'archiv'])) return 'delete';
  if (any(['updat', 'edit', 'transition', 'put', 'mov'])) return 'update';
  if (any(['expir', 'lease_expir'])) return 'expire';
  return 'other';
}

/// How a run's sentence words one kind of thing done to a task.
enum RunPhrase {
  /// Created the task.
  created,

  /// Updated it.
  updated,

  /// Moved it to another state.
  moved,

  /// Deleted it.
  deleted,

  /// Restored it.
  restored,

  /// Claimed it.
  claimed,

  /// Released the claim.
  released,

  /// Renewed the claim.
  renewed,

  /// Reclaimed the lease.
  reclaimed,

  /// Let the claim expire.
  expired,

  /// Commented on it.
  commented,

  /// Deleted a comment.
  commentDeleted,

  /// Edited a comment.
  commentEdited,

  /// Added an artifact.
  artifactAdded,

  /// Removed an artifact.
  artifactRemoved,

  /// Anything else, by its verb.
  changed,
}

/// The phrase a run's sentence words [e] with, as tix's `phraseOf`.
RunPhrase runPhraseOf(AuditEntry e) {
  switch (e.action) {
    case 'task.create':
      return RunPhrase.created;
    case 'task.update':
      return RunPhrase.updated;
    case 'task.transition':
      return RunPhrase.moved;
    case 'task.delete':
      return RunPhrase.deleted;
    case 'task.restore':
      return RunPhrase.restored;
    case 'task.claim':
      return RunPhrase.claimed;
    case 'task.release':
      return RunPhrase.released;
    case 'task.lease_renew':
      return RunPhrase.renewed;
    case 'task.reclaim':
      return RunPhrase.reclaimed;
    case 'task.lease_expire':
      return RunPhrase.expired;
  }
  final verb = auditVerb(e);
  switch (e.subjectType) {
    case 'comment':
      return switch (verb) {
        'create' => RunPhrase.commented,
        'delete' => RunPhrase.commentDeleted,
        _ => RunPhrase.commentEdited,
      };
    case 'artifact':
      return verb == 'delete'
          ? RunPhrase.artifactRemoved
          : RunPhrase.artifactAdded;
  }
  return switch (verb) {
    'create' => RunPhrase.created,
    'delete' => RunPhrase.deleted,
    'update' => RunPhrase.updated,
    _ => RunPhrase.changed,
  };
}

/// Each kind of thing a run did to one task and how often, in the order it
/// was first done; [run] is newest first, as the feed holds it.
List<(RunPhrase, int)> runPhrases(List<AuditEntry> run) {
  final counts = <RunPhrase, int>{};
  for (final e in run.reversed) {
    final p = runPhraseOf(e);
    counts[p] = (counts[p] ?? 0) + 1;
  }
  return [for (final MapEntry(:key, :value) in counts.entries) (key, value)];
}

/// Whether tix's sentence for [action] already says what it did, so a row
/// need not also show the action, as tix's `activity.Worded`.
bool auditWorded(String action) {
  const worded = {
    'task.transition',
    'task.create',
    'task.delete',
    'task.restore',
    'task.claim',
    'task.release',
    'task.lease_renew',
    'task.reclaim',
    'task.lease_expire',
    'task.update',
    'user.login',
    'user.logout',
    'member.add',
    'member.remove',
  };
  if (worded.contains(action)) return true;
  final cut = action.indexOf('.');
  final verb = cut < 0 ? action : action.substring(cut + 1);
  bool any(List<String> p) => p.any(verb.startsWith);
  return any([
    'creat',
    'add',
    'restor',
    'import',
    'delet',
    'remov',
    'revok',
    'prun',
    'archiv',
    'updat',
    'edit',
    'transition',
    'put',
    'mov',
  ]);
}
