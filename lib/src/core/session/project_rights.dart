// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/capability/server_features.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/events/invalidation.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/models/project_rights.dart';

export 'package:tix_mobile/src/data/models/project_rights.dart';

part 'project_rights.g.dart';

/// What the reader may do in the project [key], from the role the server
/// gives it there. A project the server answers as not found gives nothing;
/// one it cannot be asked about falls back to the tenant access.
@riverpod
Future<ProjectRights> projectRights(Ref ref, String key) async {
  refreshOn(ref, EventTopics.projects);
  final repo = ref.watch(projectsRepositoryProvider);
  final access = await ref.watch(currentAccessProvider.future);
  try {
    final project = await repo.project(key);
    return ProjectRights.of(project, access);
  } on TixException catch (e) {
    if (e.kind == TixErrorKind.notFound) return ProjectRights.none;
    return ProjectRights.ofAccess(access);
  }
}

/// [projectRightsProvider] as a value a screen can draw with at once: the
/// tenant access until the project's role is read, and everything while
/// neither can be read, as the server still decides.
@riverpod
ProjectRights projectRightsNow(Ref ref, String key) {
  final rights = ref.watch(projectRightsProvider(key)).value;
  if (rights != null) return rights;
  final access = ref.watch(currentAccessProvider).value;
  return access == null
      ? ProjectRights.unknown
      : ProjectRights.ofAccess(access);
}

/// Whether the active server has per-project roles and grants, judged by its
/// version.
@riverpod
Future<bool> projectAccessSupported(Ref ref) async {
  final baseUrl = await ref.watch(
    sessionControllerProvider.selectAsync((s) => s?.baseUrl),
  );
  if (baseUrl == null) return false;
  final version = await ref
      .watch(authRepositoryProvider)
      .serverVersion(baseUrl);
  return supportsProjectAccess(version);
}
