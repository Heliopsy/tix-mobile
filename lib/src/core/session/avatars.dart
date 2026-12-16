// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/capability/server_features.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/data/repositories/avatar_repository.dart';

export 'package:tix_mobile/src/data/repositories/avatar_repository.dart';

part 'avatars.g.dart';

/// Pictures of the active connection's actors, kept while it stays active.
@Riverpod(keepAlive: true)
AvatarRepository avatarRepository(Ref ref) =>
    AvatarRepository(ref.watch(sessionApiProvider));

/// The picture of actor [actorId] whose digest is [digest]; a new digest
/// reads it again.
@riverpod
Future<Uint8List> actorAvatarImage(Ref ref, String actorId, String digest) =>
    ref.watch(avatarRepositoryProvider).image(actorId);

/// Whether the active server has actor pictures, judged by its version.
@riverpod
Future<bool> avatarsSupported(Ref ref) async {
  final baseUrl = await ref.watch(
    sessionControllerProvider.selectAsync((s) => s?.baseUrl),
  );
  if (baseUrl == null) return false;
  final version = await ref
      .watch(authRepositoryProvider)
      .serverVersion(baseUrl);
  return supportsAvatars(version);
}
