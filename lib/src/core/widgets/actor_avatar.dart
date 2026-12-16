// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/session/avatars.dart';

/// An actor's avatar: their picture when they carry one, read with the
/// active session, else their monogram or [icon].
class ActorAvatar extends ConsumerWidget {
  /// The avatar of actor [actorId], named [label], whose picture's digest is
  /// [digest]; empty draws the monogram without a request.
  const ActorAvatar({
    required this.actorId,
    required this.label,
    required this.digest,
    this.seed = '',
    this.hued = true,
    this.size = 34,
    this.icon,
    super.key,
  });

  /// The actor's id, which the picture is read by.
  final String actorId;

  /// The actor's name, for the monogram and the picture's label.
  final String label;

  /// The picture's digest, `avatar_image`.
  final String digest;

  /// What the hue is derived from; [label] when empty.
  final String seed;

  /// Whether the colour comes from [seed] rather than the accent.
  final bool hued;

  /// The diameter.
  final double size;

  /// An icon drawn in place of initials when there is no picture.
  final IconData? icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = digest.isEmpty || actorId.isEmpty
        ? null
        : ref.watch(actorAvatarImageProvider(actorId, digest)).value;
    return TixAvatar(
      label: label,
      seed: seed,
      hued: hued,
      size: size,
      icon: icon,
      image: bytes == null || bytes.isEmpty ? null : MemoryImage(bytes),
    );
  }
}
