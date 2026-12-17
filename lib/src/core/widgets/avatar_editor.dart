// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/platform/attachments.dart';
import 'package:tix_mobile/src/core/session/avatars.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/core/widgets/actor_avatar.dart';
import 'package:tix_mobile/src/data/models/actor.dart';

/// The Picture section: an actor's picture with Choose, Take photo and
/// Remove. tix decides what it accepts; a refusal shows above the buttons.
class AvatarEditor extends ConsumerStatefulWidget {
  /// Edits the picture of [actor], addressed as [actorRef] (`~` for the
  /// caller). [onChanged] runs after each change tix accepted.
  const AvatarEditor({
    required this.actor,
    this.actorRef = '~',
    this.onChanged,
    super.key,
  });

  /// Whose picture it is.
  final Actor actor;

  /// How the picture route names [actor].
  final String actorRef;

  /// Refreshes what the screen shows of [actor].
  final VoidCallback? onChanged;

  @override
  ConsumerState<AvatarEditor> createState() => _AvatarEditorState();
}

enum _Busy { none, upload, remove }

class _AvatarEditorState extends ConsumerState<AvatarEditor> {
  String? _digest;
  Object? _refusal;
  _Busy _busy = _Busy.none;

  String get _current => _digest ?? widget.actor.avatarImage;

  @override
  void didUpdateWidget(AvatarEditor old) {
    super.didUpdateWidget(old);
    if (old.actor.avatarImage != widget.actor.avatarImage) _digest = null;
  }

  Future<void> _upload(Future<PickedFile?> Function(Attachments) pick) async {
    final file = await pick(ref.read(attachmentsProvider));
    if (file == null || !mounted) return;
    final l10n = context.l10n;
    setState(() {
      _busy = _Busy.upload;
      _refusal = null;
    });
    try {
      final actor = await ref
          .read(avatarRepositoryProvider)
          .set(
            widget.actorRef,
            name: file.name,
            contentType: file.mimeType,
            data: base64Encode(file.bytes),
          );
      if (!mounted) return;
      setState(() => _digest = actor.avatarImage);
      _changed(l10n.avatarSaved);
    } on Object catch (e) {
      if (mounted) setState(() => _refusal = e);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  Future<void> _remove() async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.avatarRemoveTitle,
      body: l10n.avatarRemoveBody(widget.actor.label),
      action: l10n.avatarRemove,
    );
    if (!ok || !mounted) return;
    setState(() {
      _busy = _Busy.remove;
      _refusal = null;
    });
    try {
      await ref.read(avatarRepositoryProvider).remove(widget.actorRef);
      if (!mounted) return;
      setState(() => _digest = '');
      _changed(l10n.avatarRemoved);
    } on Object catch (e) {
      if (mounted) setState(() => _refusal = e);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  void _changed(String said) {
    ref.invalidate(tasksRepositoryProvider);
    widget.onChanged?.call();
    showTixToast(context, said, tone: TixTone.ok);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actor = widget.actor;
    final has = _current.isNotEmpty;
    final idle = _busy == _Busy.none;
    final refusal = _refusal;
    return TixSection(
      key: const Key('avatar.section'),
      title: l10n.avatarTitle,
      subtitle: l10n.avatarHelp,
      children: [
        Padding(
          padding: const EdgeInsets.all(TixSpace.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (refusal != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: TixSpace.s3),
                  child: TixNotice(
                    errorDetail(l10n, refusal),
                    key: const Key('avatar.refusal'),
                    tone: TixNoticeTone.danger,
                  ),
                ),
              Wrap(
                spacing: TixSpace.s4,
                runSpacing: TixSpace.s3,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ActorAvatar(
                    key: const Key('avatar.current'),
                    actorId: actor.id,
                    label: actor.label,
                    digest: _current,
                    seed: actor.handle.isEmpty ? actor.id : actor.handle,
                    size: TixSize.target + TixSpace.s4,
                  ),
                  Wrap(
                    spacing: TixSpace.s2,
                    runSpacing: TixSpace.s2,
                    children: [
                      TixButton(
                        key: const Key('avatar.choose'),
                        label: has ? l10n.avatarReplace : l10n.avatarChoose,
                        icon: Icons.image_outlined,
                        busy: _busy == _Busy.upload,
                        onPressed: idle
                            ? () => unawaited(_upload((a) => a.pickImage()))
                            : null,
                      ),
                      if (ref.watch(attachmentsProvider).hasCamera)
                        TixButton(
                          key: const Key('avatar.photo'),
                          label: l10n.avatarTakePhoto,
                          icon: Icons.photo_camera_outlined,
                          onPressed: idle
                              ? () => unawaited(_upload((a) => a.takePhoto()))
                              : null,
                        ),
                      if (has)
                        TixButton.danger(
                          key: const Key('avatar.remove'),
                          label: l10n.avatarRemove,
                          icon: Icons.delete_outline,
                          busy: _busy == _Busy.remove,
                          onPressed: idle ? () => unawaited(_remove()) : null,
                        ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
