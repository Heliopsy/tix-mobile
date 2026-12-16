// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/events/invalidation.dart';
import 'package:tix_mobile/src/core/session/project_rights.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/features/projects/application/project_admin.dart';
import 'package:tix_mobile/src/features/projects/application/projects.dart';

part 'project_access.g.dart';

/// Whether project [key] is restricted and who holds a grant on it, read
/// again whenever who may use a project changes.
@riverpod
class ProjectAccessGrants extends _$ProjectAccessGrants {
  @override
  Future<ProjectAccess> build(String key) {
    refreshOn(ref, {EventTopics.accessChanged});
    return ref.watch(projectsRepositoryProvider).access(key);
  }

  /// Gives [subject], a handle or `group:NAME`, the [role] here. A refusal
  /// is thrown to the caller.
  Future<void> grant(String subject, ProjectRole role) async {
    await ref.read(projectsRepositoryProvider).grant(key, subject, role);
    _changed();
  }

  /// Removes the grant [subject] holds here.
  Future<void> ungrant(String subject) async {
    await ref.read(projectsRepositoryProvider).ungrant(key, subject);
    _changed();
  }

  /// Restricts the project, or opens it to the whole tenant.
  Future<void> restrict({required bool restricted}) async {
    await ref
        .read(projectsRepositoryProvider)
        .restrict(key, restricted: restricted);
    _changed();
  }

  void _changed() {
    if (!ref.mounted) return;
    ref
      ..invalidate(projectRightsProvider(key))
      ..invalidate(projectSettingsProvider(key))
      ..invalidate(projectsProvider)
      ..invalidateSelf();
  }
}

/// The people and agents a grant may name, from the tenant's directory.
@riverpod
Future<List<Actor>> grantCandidates(Ref ref) =>
    ref.watch(tasksRepositoryProvider).actors();
