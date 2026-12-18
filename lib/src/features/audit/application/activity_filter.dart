// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:meta/meta.dart';

/// One term of an activity filter expression, as the reader wrote it.
///
/// tix reads the expression (`filter` on `audit.list`); the app splits it
/// only to draw each term as a pill and to add, flip or drop one. It follows
/// tix's tokenizer: spaces split, double quotes hold spaces, a leading `-`
/// excludes and the first `:` divides key from value.
@immutable
class ActivityTerm {
  /// A term written [raw], selecting [value] by [key].
  const ActivityTerm({
    required this.raw,
    required this.key,
    required this.value,
    this.negated = false,
  });

  /// The term [raw] means, read as tix reads one token of an expression.
  factory ActivityTerm.parse(String raw) {
    final text = raw.trim();
    if (text.startsWith('"')) {
      return ActivityTerm(raw: text, key: '', value: _unquote(text));
    }
    final negated = text.startsWith('-') && text.length > 1;
    final body = negated ? text.substring(1) : text;
    final cut = body.indexOf(':');
    if (cut <= 0) {
      return ActivityTerm(
        raw: text,
        key: '',
        value: _unquote(body),
        negated: negated,
      );
    }
    final key = body.substring(0, cut).trim().toLowerCase();
    return ActivityTerm(
      raw: text,
      key: _aliases[key] ?? key,
      value: _unquote(body.substring(cut + 1)).trim(),
      negated: negated,
    );
  }

  /// A term selecting [value] by [key], quoted when the value needs it.
  factory ActivityTerm.of(String key, String value, {bool negated = false}) {
    final v = value.contains(' ') || value.contains('"')
        ? '"${value.replaceAll('"', '')}"'
        : value;
    final body = key.isEmpty ? v : '$key:$v';
    return ActivityTerm.parse(negated ? '-$body' : body);
  }

  static const _aliases = {'type': 'action', 'q': 'text'};

  static String _unquote(String s) => s.replaceAll('"', '');

  /// The term as written in the expression.
  final String raw;

  /// What it selects by: actor, project, task, kind, action, source, via,
  /// token, since, until or text; empty for a bare word. `type` reads as
  /// action and `q` as text, as tix reads them.
  final String key;

  /// What it selects, without quotes.
  final String value;

  /// Whether it excludes rather than selects.
  final bool negated;

  /// Whether it bounds the time window, which cannot be negated.
  bool get isTime => key == 'since' || key == 'until';

  /// Free text, a bare word or a `text:` term.
  bool get isText => key.isEmpty || key == 'text';

  /// The same term excluding instead of selecting, or the other way round.
  ActivityTerm get flipped =>
      ActivityTerm.of(key, value, negated: !negated && !isTime);

  /// The same term selecting.
  ActivityTerm get positive => negated ? flipped : this;

  /// What two terms that mean the same thing share.
  String get canonical {
    final v = _folded.contains(key) ? value.toLowerCase() : value;
    return '${negated ? '-' : ''}${key == 'text' ? '' : key}:$v';
  }

  static const _folded = {
    'actor',
    'project',
    'task',
    'kind',
    'action',
    'via',
    'source',
  };

  @override
  bool operator ==(Object other) =>
      other is ActivityTerm && other.canonical == canonical;

  @override
  int get hashCode => canonical.hashCode;

  @override
  String toString() => raw;
}

/// Reads and edits an activity filter expression as a list of terms.
abstract final class ActivityExpr {
  /// The channels People only leaves out: changes nobody made by hand.
  static const peopleOnly = ['-via:system', '-via:sync', '-via:import'];

  /// The windows the time control offers, as `since:` ages.
  static const ages = ['1h', '24h', '7d', '30d'];

  /// The terms of [expr], in order.
  static List<ActivityTerm> terms(String expr) {
    final out = <ActivityTerm>[];
    var start = -1;
    var open = false;
    for (var i = 0; i < expr.length; i++) {
      final c = expr[i];
      if (c == '"') {
        if (start < 0) start = i;
        open = !open;
      } else if (c == ' ' && !open) {
        if (start >= 0) out.add(ActivityTerm.parse(expr.substring(start, i)));
        start = -1;
      } else if (start < 0) {
        start = i;
      }
    }
    if (start >= 0) {
      final tail = expr.substring(start);
      out.add(ActivityTerm.parse(open ? '$tail"' : tail));
    }
    return [
      for (final t in out)
        if (t.value.isNotEmpty || t.key.isNotEmpty) t,
    ];
  }

  /// [terms] written as one expression.
  static String join(Iterable<ActivityTerm> terms) =>
      terms.map((t) => t.raw).join(' ');

  /// Whether [expr] holds [term], however it was spelled.
  static bool has(String expr, ActivityTerm term) => terms(expr).contains(term);

  /// [expr] with [term] added, replacing its opposite if that is there;
  /// unchanged when it already holds it.
  static String add(String expr, ActivityTerm term) {
    final all = terms(expr);
    if (all.contains(term)) return expr;
    final opposite = term.flipped;
    final i = all.indexOf(opposite);
    if (i >= 0 && !term.isTime) {
      all[i] = term;
      return join(all);
    }
    return join([...all, term]);
  }

  /// [expr] without [term].
  static String remove(String expr, ActivityTerm term) =>
      join(terms(expr).where((t) => t != term));

  /// [expr] with [term] taken out when it is there, else added.
  static String toggle(String expr, ActivityTerm term) =>
      has(expr, term) ? remove(expr, term) : add(expr, term);

  /// [expr] with its [index]th term flipped between include and exclude.
  static String flip(String expr, int index) {
    final all = terms(expr);
    if (index < 0 || index >= all.length || all[index].isTime) return expr;
    all[index] = all[index].flipped;
    return join(all);
  }

  /// [expr] with its time window replaced by [since] and [until]; null
  /// leaves that bound out.
  static String window(String expr, {String? since, String? until}) => join([
    ...terms(expr).where((t) => !t.isTime),
    if (since != null) ActivityTerm.of('since', since),
    if (until != null) ActivityTerm.of('until', until),
  ]);

  /// The `since:` value in force, or null.
  static String? since(String expr) =>
      terms(expr).where((t) => t.key == 'since').lastOrNull?.value;

  /// The `until:` value in force, or null.
  static String? until(String expr) =>
      terms(expr).where((t) => t.key == 'until').lastOrNull?.value;

  /// Whether People only is on: every one of its exclusions is there.
  static bool hasPeopleOnly(String expr) =>
      peopleOnly.every((t) => has(expr, ActivityTerm.parse(t)));

  /// [expr] with People only switched.
  static String togglePeopleOnly(String expr) {
    final on = hasPeopleOnly(expr);
    var next = expr;
    for (final raw in peopleOnly) {
      final t = ActivityTerm.parse(raw);
      next = on ? remove(next, t) : add(next, t);
    }
    return next;
  }

  /// The term whose removal widens the result most usefully, as tix's
  /// `activityNarrowest` ranks them; null for an empty expression.
  static ActivityTerm? narrowest(String expr) {
    const rank = {
      'task': 9,
      'token': 8,
      'action': 7,
      '': 6,
      'text': 6,
      'actor': 5,
      'project': 4,
      'kind': 3,
      'until': 2,
      'since': 2,
      'via': 1,
      'source': 1,
    };
    ActivityTerm? best;
    for (final t in terms(expr)) {
      if (best == null || (rank[t.key] ?? 0) >= (rank[best.key] ?? 0)) {
        best = t;
      }
    }
    return best;
  }

  /// [at] as an RFC 3339 instant in UTC, whole seconds, for `since:` and
  /// `until:`.
  static String instant(DateTime at) {
    final u = at.toUtc();
    String two(int n) => n.toString().padLeft(2, '0');
    return '${u.year.toString().padLeft(4, '0')}-${two(u.month)}-'
        '${two(u.day)}T${two(u.hour)}:${two(u.minute)}:${two(u.second)}Z';
  }
}
