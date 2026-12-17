// SPDX-License-Identifier: AGPL-3.0-or-later

/// What a reader may do in one project, and who may use a project.
library;

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show Project, ProjectGrant;
import 'package:tix_mobile/src/data/models/access.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show ProjectAccess, ProjectGrant;

/// What a grant lets its subject do in one project, as tix names it.
enum ProjectRole {
  /// Hides the project.
  none,

  /// Reads the project and its tasks.
  viewer,

  /// Works on tasks.
  member,

  /// Also deletes and imports tasks.
  maintainer,

  /// Also changes the project and who may use it.
  manager;

  /// The name tix sends and accepts.
  String get value => name;

  /// The role named [value], null for none or one this app does not know.
  static ProjectRole? parse(String? value) {
    final v = value?.trim().toLowerCase();
    return values.where((r) => r.name == v).firstOrNull;
  }
}

/// The prefix of a grant subject that names a group, as tix spells it.
const groupSubjectPrefix = 'group:';

/// Whether the grant is to a group rather than one actor.
extension ProjectGrantKind on ProjectGrant {
  /// The role granted, none when the server names one this app does not
  /// know.
  ProjectRole get projectRole => ProjectRole.parse(role) ?? ProjectRole.none;

  /// True for a grant to every member of a group.
  bool get toGroup =>
      group.isNotEmpty || subject.toLowerCase().startsWith(groupSubjectPrefix);
}

/// What the reader may do in one project.
///
/// Built from the project's `your_role`, which the server works out from
/// grants, restrictions and the token, and from the tenant [Access] when the
/// server sends no role. It only decides what a screen offers; the server
/// still decides every write.
@immutable
class ProjectRights {
  const ProjectRights._(this._scopes, {this.role});

  /// The rights [role] carries, as tix's `ProjectRole.Scopes` lists them.
  factory ProjectRights.ofRole(ProjectRole role) =>
      ProjectRights._(roleScopes[role]!, role: role);

  /// The rights the tenant [access] gives in any project, for a server that
  /// sends no `your_role`.
  factory ProjectRights.ofAccess(Access access) => ProjectRights._({
    for (final s in roleScopes[ProjectRole.manager]!)
      if (access.hasValue(s)) s,
  });

  /// The rights in [project]: its `your_role` when set, else [access]'s.
  factory ProjectRights.of(Project? project, Access access) {
    final role = ProjectRole.parse(project?.yourRole);
    return role == null
        ? ProjectRights.ofAccess(access)
        : ProjectRights.ofRole(role);
  }

  /// Nothing at all.
  static const none = ProjectRights._({}, role: ProjectRole.none);

  /// Everything a role can give, for a reader whose access cannot be read:
  /// the screen offers it and the server decides.
  static const unknown = ProjectRights._(_manager);

  static const Set<String> _viewer = {
    'task:read',
    'project:read',
    'workflow:read',
    'event:subscribe',
  };
  static const Set<String> _member = {
    ..._viewer,
    'task:write',
    'task:transition',
    'task:claim',
    'comment:write',
    'artifact:write',
    'export',
  };
  static const Set<String> _maintainer = {..._member, 'task:delete', 'import'};
  static const Set<String> _manager = {
    ..._maintainer,
    'project:write',
    'task:reclaim',
    'task:approve',
  };

  /// The project scopes each role holds, each role everything the one
  /// before it holds.
  static const roleScopes = <ProjectRole, Set<String>>{
    ProjectRole.none: {},
    ProjectRole.viewer: _viewer,
    ProjectRole.member: _member,
    ProjectRole.maintainer: _maintainer,
    ProjectRole.manager: _manager,
  };

  final Set<String> _scopes;

  /// The role the server said, null when it said none and the tenant
  /// access decided.
  final ProjectRole? role;

  /// Whether a project role decides [scope], so a project's rights answer
  /// for it rather than the tenant access.
  static bool governs(String scope) =>
      roleScopes[ProjectRole.manager]!.contains(scope);

  /// Whether the rights hold the scope [scope].
  bool has(String scope) => _scopes.contains(scope);

  /// Reads the project and its tasks.
  bool get canRead => has('task:read');

  /// Creates and edits tasks.
  bool get canWrite => has('task:write');

  /// Moves tasks through the workflow.
  bool get canTransition => has('task:transition');

  /// Claims tasks.
  bool get canClaim => has('task:claim');

  /// Writes comments.
  bool get canComment => has('comment:write');

  /// Attaches artifacts.
  bool get canAttach => has('artifact:write');

  /// Deletes tasks.
  bool get canDelete => has('task:delete');

  /// Imports tasks.
  bool get canImport => has('import');

  /// Changes the project, its fields and who may use it.
  bool get canManage => has('project:write');

  /// Force-releases another's claim.
  bool get canReclaim => has('task:reclaim');

  /// Whether the reader may read and change nothing in the project's tasks.
  bool get viewOnly => canRead && !canWrite && !canTransition;

  @override
  bool operator ==(Object other) =>
      other is ProjectRights &&
      other.role == role &&
      other._scopes.length == _scopes.length &&
      other._scopes.containsAll(_scopes);

  @override
  int get hashCode => Object.hash(role, Object.hashAllUnordered(_scopes));
}
