// SPDX-License-Identifier: AGPL-3.0-or-later

/// tix's task access levels and the feature flags the app reads from
/// `whoami`.
library;

/// The flag that turns on task access levels and ceilings.
const levelsFlag = 'task-access-levels';

/// The flag that turns on visibility modes for agents and tokens.
const visibilityFlag = 'agent-visibility';

/// How sensitive a task is, least sensitive first, as tix's
/// `core.AccessLevels` orders them. A reader whose ceiling is a level reads
/// every task at or below it.
enum AccessLevel {
  /// Anyone who may read the project.
  public,

  /// Ordinary work, the default for a new task.
  internal,

  /// Kept from viewers and from agents held below it.
  confidential,

  /// Only tenant admins and explicit grants.
  restricted;

  /// The name tix sends and accepts.
  String get value => name;

  /// Whether this level is at or below [ceiling].
  bool within(AccessLevel ceiling) => index <= ceiling.index;

  /// The level named [value], ignoring case and space; null for an empty or
  /// unknown name.
  static AccessLevel? parse(String? value) {
    final v = value?.trim().toLowerCase() ?? '';
    for (final l in values) {
      if (l.name == v) return l;
    }
    return null;
  }

  /// Every level at or below [ceiling], least sensitive first.
  static List<AccessLevel> upTo(AccessLevel ceiling) => [
    for (final l in values)
      if (l.within(ceiling)) l,
  ];
}

/// What a visibility mode holds an agent or a token to.
enum VisibilityMode {
  /// Whatever its grants and ceilings allow.
  grant,

  /// The tasks open to a claim now, plus those it holds and created.
  claimable,

  /// The tasks assigned to it, plus those it holds and created.
  assigned;

  /// The name tix sends and accepts.
  String get value => name;

  /// The mode named [value]; [grant] for an empty one, as tix leaves the
  /// field out for it; null for one this app does not know.
  static VisibilityMode? parse(String? value) {
    final v = value?.trim().toLowerCase() ?? '';
    if (v.isEmpty) return grant;
    for (final m in values) {
      if (m.name == v) return m;
    }
    return null;
  }
}
