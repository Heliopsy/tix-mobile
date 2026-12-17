// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:typed_data';

import 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show Actor, AvatarFile;
import 'package:tix_mobile/src/data/api/tix_api.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart' show Actor;

/// Actors' pictures on one connection: read with their ETag and kept in
/// memory, so an unchanged picture costs a 304 and no bytes.
class AvatarRepository {
  /// Reads through [_api].
  AvatarRepository(this._api);

  final TixApi _api;

  /// How many pictures are kept before the least recently read goes.
  static const capacity = 256;

  final _kept = <String, ({Uint8List bytes, String etag})>{};

  /// The picture of actor [actorId] (`actor.avatar`).
  Future<Uint8List> image(String actorId) async {
    final kept = _kept.remove(actorId);
    final got = await _api.actorAvatarImage(actorId, etag: kept?.etag ?? '');
    final fresh = got.bytes;
    final entry = fresh == null && kept != null
        ? kept
        : (bytes: fresh ?? Uint8List(0), etag: got.etag);
    _kept[actorId] = entry;
    if (_kept.length > capacity) _kept.remove(_kept.keys.first);
    return entry.bytes;
  }

  /// Sets the picture of actor [actorRef], `~` for the caller
  /// (`actor.avatar.set`), from a file [name] of [contentType] whose bytes
  /// are [data] in base64. tix checks and re-encodes it.
  Future<Actor> set(
    String actorRef, {
    required String name,
    required String contentType,
    required String data,
  }) async {
    final actor = await _api.actor.avatarSet(
      actorRef,
      AvatarFile(name: name, contentType: contentType, data: data),
    );
    _kept.remove(actor.id);
    return actor;
  }

  /// Removes the picture of actor [actorRef], `~` for the caller
  /// (`actor.avatar.remove`).
  Future<void> remove(String actorRef) async {
    await _api.actor.avatarRemove(actorRef);
    _kept.remove(actorRef);
  }
}
