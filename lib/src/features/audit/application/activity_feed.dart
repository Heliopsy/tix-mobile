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

/// A row: one entry, or a run of entries tix marks as one stretch of
/// back-to-back work, newest first.
final class FeedRun extends FeedLine {
  /// A row of [entries], newest first.
  const FeedRun(this.entries);

  /// The entries, newest first; never empty.
  final List<AuditEntry> entries;

  /// The newest entry, which names the row.
  AuditEntry get latest => entries.first;

  /// Whether it stands for more than one entry.
  bool get folded => entries.length > 1;

  /// tix's sentence for the whole run, empty for a single entry.
  String get summary => folded ? (latest.display?.run?.summary ?? '') : '';

  /// How many entries the run holds by tix's count, which can exceed the
  /// entries loaded when a run outgrows a page.
  int get count {
    final told = latest.display?.run?.count ?? 0;
    return told > entries.length ? told : entries.length;
  }
}

/// [items], newest first, as day headings and rows, with the entries of
/// one run (`display.run.first_seq`, from a listing that asked tix to
/// fold) drawn as one row. An entry without a run stands alone. [dayOf]
/// gives the reader's calendar day of an instant; a run never crosses a
/// heading.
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
    final id = e.display?.run?.firstSeq;
    if (current != null &&
        id != null &&
        current.last.display?.run?.firstSeq == id) {
      current.add(e);
    } else {
      close();
      run = [e];
    }
  }
  close();
  return out;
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
