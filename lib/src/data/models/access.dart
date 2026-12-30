// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart' show Scope;
import 'package:tix_mobile/src/data/models/access_level.dart';
import 'package:tix_mobile/src/data/models/actor.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart' show Scope;
export 'package:tix_mobile/src/data/models/access_level.dart';

/// What the active credential may do, read from `whoami`.
///
/// It mirrors tix's `Actor.HasScope`: scopes granted directly, then the
/// role's bundle, with `*` covering everything except `global:admin`,
/// `account:read`, `scim:provision` and `caldav`, which count only when
/// named. Screens use it to leave out
/// what the server would refuse; the server still decides.
@immutable
class Access {
  /// The access [actor] has.
  const Access(this.actor);

  /// Nothing at all: before `whoami` answers, or for a credential it
  /// refuses.
  static const none = Access(Actor());

  /// The actor `whoami` answered with.
  final Actor actor;

  static const _named = {
    'global:admin',
    'account:read',
    'scim:provision',
    'caldav',
  };

  /// The scopes each role grants, as tix's `Role.Scopes` lists them.
  static const roleScopes = <Role, List<String>>{
    Role.viewer: [
      'task:read',
      'project:read',
      'workflow:read',
      'event:subscribe',
      'audit:read',
    ],
    Role.member: [
      'task:read',
      'task:write',
      'task:transition',
      'task:claim',
      'project:read',
      'workflow:read',
      'comment:write',
      'artifact:write',
      'event:subscribe',
      'audit:read',
      'export',
    ],
    Role.admin: ['*'],
  };

  /// Whether the actor holds [scope], directly or by role.
  bool has(Scope scope) => hasValue(scope.value);

  /// Whether the actor holds the scope named [scope], for scopes the
  /// generated enum does not list yet.
  bool hasValue(String scope) {
    final direct = actor.scopes;
    if (_named.contains(scope)) return direct.contains(scope);
    if (direct.contains('*') || direct.contains(scope)) return true;
    final role = roleScopes[actor.role] ?? const <String>[];
    return role.contains('*') || role.contains(scope);
  }

  /// Whether the actor may act as a global admin right now.
  bool get globalAdmin => actor.globalAdmin;

  /// The project a project-scoped token is confined to, or empty.
  String get projectId => actor.projectId;

  /// Whether the feature flag [name] is on for the tenant, as `whoami`'s
  /// `features` lists them.
  bool feature(String name) => actor.features.contains(name);

  /// Whether task access levels are on.
  bool get levelsOn => feature(levelsFlag);

  /// Whether visibility modes are on.
  bool get visibilityOn => feature(visibilityFlag);

  /// Whether any flag `access.explain` reports on is on, so explaining
  /// access has something to say beyond grants and scopes.
  bool get explainOn => levelsOn || visibilityOn;

  /// The highest level the credential reads in the project [projectId]:
  /// its entry in `ceilings`, else the default. Every level when levels are
  /// on and the server sends no ceilings, as for an admin; null while off.
  AccessLevel? ceilingIn(String projectId) {
    if (!levelsOn) return null;
    final c = actor.ceilings;
    if (c == null) return AccessLevel.restricted;
    return AccessLevel.parse(c.projects[projectId]) ??
        AccessLevel.parse(c.defaultValue) ??
        AccessLevel.restricted;
  }

  /// The levels the credential may give a task in [projectId], least
  /// sensitive first; empty while levels are off.
  List<AccessLevel> levelsIn(String projectId) {
    final ceiling = ceilingIn(projectId);
    return ceiling == null ? const [] : AccessLevel.upTo(ceiling);
  }

  /// What the credential in use is held to, as `whoami`'s
  /// `effective_visibility` says (`grant`, `claimable`, `assigned` or
  /// `claimable+assigned`); null while visibility modes are off.
  List<VisibilityMode>? get effectiveVisibility {
    if (!visibilityOn) return null;
    final modes = [
      for (final part in actor.effectiveVisibility.split('+'))
        ?VisibilityMode.parse(part),
    ];
    return modes.isEmpty ? const [VisibilityMode.grant] : modes;
  }

  @override
  bool operator ==(Object other) => other is Access && other.actor == actor;

  @override
  int get hashCode => actor.hashCode;
}
