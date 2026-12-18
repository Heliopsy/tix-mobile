// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/l10n/via_label.dart';
import 'package:tix_mobile/src/core/time/times.dart';
import 'package:tix_mobile/src/core/widgets/actor_avatar.dart';
import 'package:tix_mobile/src/core/widgets/copy_json.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/wire.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_words.dart';

/// What a feed row does when a part of it is pressed.
class ActivityRowActions {
  /// Row actions.
  const ActivityRowActions({
    required this.addTerm,
    required this.openEntry,
    required this.openTask,
  });

  /// Adds a term to the filter.
  final ValueChanged<ActivityTerm> addTerm;

  /// Shows an entry's detail.
  final ValueChanged<AuditEntry> openEntry;

  /// Opens a task by its project's key and its reference.
  final void Function(String projectKey, String ref) openTask;
}

/// One row of the Activity feed: the actor's picture, what happened as a
/// sentence with the actor and the record pressable, and a line naming the
/// project, kind, channel and time, each narrowing the feed. A folded run
/// counts its entries and opens them in place.
class ActivityRow extends StatefulWidget {
  /// Draws [run].
  const ActivityRow({
    required this.run,
    required this.vocab,
    required this.actions,
    this.selectedSeq,
    super.key,
  });

  /// The entries the row stands for, newest first.
  final FeedRun run;

  /// What names actors, projects and kinds.
  final ActivityVocab vocab;

  /// What pressing a part does.
  final ActivityRowActions actions;

  /// The entry shown beside the feed, if any.
  final int? selectedSeq;

  @override
  State<ActivityRow> createState() => _ActivityRowState();
}

class _ActivityRowState extends State<ActivityRow> {
  var _open = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tix;
    final run = widget.run;
    final e = run.latest;
    final d = e.display;
    final vocab = widget.vocab;
    final add = widget.actions.addTerm;
    final actor = d?.actor;
    final actorName = actor?.name.isNotEmpty ?? false
        ? actor!.name
        : e.actorId.isEmpty
        ? l10n.auditSystem
        : e.actorId;
    final actorTerm = actor == null
        ? null
        : ActivityTerm.of(
            'actor',
            actor.handle.isNotEmpty ? '@${actor.handle}' : actor.id,
          );
    final sentence = run.folded
        ? '$actorName ${activityRunPredicate(l10n, vocab, run.entries)}'
        : (d?.summary.isNotEmpty ?? false)
        ? d!.summary
        : '$actorName ${vocab.action(e.action)}';
    final subject = run.folded ? (d?.task?.ref ?? '') : (d?.subjectLabel ?? '');
    final ref = d?.task?.ref.isNotEmpty ?? false
        ? d!.task!.ref
        : (d?.subjectRef ?? '');
    final project = d?.project;
    final projectKey = project?.key.isNotEmpty ?? false
        ? project!.key
        : ref.contains('-')
        ? ref.substring(0, ref.lastIndexOf('-'))
        : '';
    final known = project == null ? null : vocab.project(project.key);
    final at = e.occurredAt;
    final via = e.via;
    final viaWords = viaLabel(l10n, via);
    final selected = run.entries.any((x) => x.seq == widget.selectedSeq);
    final json = wireJson(e);
    return Material(
      key: Key('audit.${e.seq}'),
      color: selected ? t.accentSoft : Colors.transparent,
      child: InkWell(
        onTap: () => widget.actions.openEntry(e),
        onLongPress: json == null
            ? null
            : () => unawaited(copyJson(context, json)),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: TixSpace.s4,
            vertical: TixSpace.s2,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Semantics(
                  button: actorTerm != null,
                  label: actorName,
                  child: GestureDetector(
                    onTap: actorTerm == null ? null : () => add(actorTerm),
                    onLongPress: actorTerm == null
                        ? null
                        : () => add(actorTerm.flipped),
                    child: ActorAvatar(
                      actorId: actor?.id ?? '',
                      label: actorName,
                      digest: avatarDigest(actor?.avatarUrl ?? ''),
                      icon: actor == null ? Icons.memory : null,
                      size: 32,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: TixSpace.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Sentence(
                      text: sentence,
                      actor: actor == null ? '' : actorName,
                      subject: subject,
                      onActor: actorTerm == null ? null : () => add(actorTerm),
                      onSubject: ref.isNotEmpty && projectKey.isNotEmpty
                          ? () => widget.actions.openTask(projectKey, ref)
                          : () => widget.actions.openEntry(e),
                    ),
                    const SizedBox(height: 2),
                    Wrap(
                      spacing: TixSpace.s1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (project != null && project.key.isNotEmpty)
                          GestureDetector(
                            onLongPress: () => add(
                              ActivityTerm.of(
                                'project',
                                project.key,
                                negated: true,
                              ),
                            ),
                            child: Semantics(
                              label: project.name,
                              child: known == null
                                  ? ProjectChip(
                                      projectKey: project.key,
                                      colour: project.color,
                                      onTap: () => add(
                                        ActivityTerm.of('project', project.key),
                                      ),
                                    )
                                  : ProjectChip.of(
                                      known,
                                      onTap: () => add(
                                        ActivityTerm.of('project', project.key),
                                      ),
                                    ),
                            ),
                          ),
                        if (!auditWorded(e.action) && !run.folded)
                          TixBadge(vocab.action(e.action)),
                        if (e.subjectType.isNotEmpty)
                          TixMetaLink(
                            label: vocab.kind(l10n, e.subjectType),
                            tooltip: l10n.activityNarrowTo(
                              vocab.kind(l10n, e.subjectType),
                            ),
                            onTap: () =>
                                add(ActivityTerm.of('kind', e.subjectType)),
                            onLongPress: () => add(
                              ActivityTerm.of(
                                'kind',
                                e.subjectType,
                                negated: true,
                              ),
                            ),
                          ),
                        if (viaWords != null && via != null)
                          TixMetaLink(
                            label: viaWords,
                            icon: Icons.call_split,
                            tooltip: l10n.activityNarrowTo(
                              vocab.via(l10n, via.kind),
                            ),
                            onTap: () => add(ActivityTerm.of('via', via.kind)),
                            onLongPress: () => add(
                              ActivityTerm.of('via', via.kind, negated: true),
                            ),
                          ),
                        if (run.folded)
                          TixMetaLink(
                            key: Key('audit.run.${e.seq}'),
                            label: l10n.activityRunEntries(run.entries.length),
                            icon: _open ? Icons.expand_less : Icons.expand_more,
                            onTap: () => setState(() => _open = !_open),
                          ),
                        if (at != null)
                          Tooltip(
                            message: context.times.stamp(at),
                            child: Text(
                              context.times.ago(at),
                              style: TextStyle(
                                fontSize: TixText.xs,
                                color: t.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                    if (run.folded && _open)
                      for (final x in run.entries)
                        _RunEntry(
                          entry: x,
                          vocab: vocab,
                          selected: x.seq == widget.selectedSeq,
                          onTap: () => widget.actions.openEntry(x),
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One entry under an opened run.
class _RunEntry extends StatelessWidget {
  const _RunEntry({
    required this.entry,
    required this.vocab,
    required this.selected,
    required this.onTap,
  });

  final AuditEntry entry;
  final ActivityVocab vocab;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final at = entry.occurredAt;
    final summary = entry.display?.summary ?? '';
    return InkWell(
      key: Key('audit.entry.${entry.seq}'),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: TixSize.controlSmall),
        padding: const EdgeInsets.symmetric(vertical: TixSpace.s1),
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: selected ? t.accent : t.line, width: 2),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(start: TixSpace.s2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  summary.isEmpty ? vocab.action(entry.action) : summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: TixText.xs, color: t.ink),
                ),
              ),
              if (at != null) ...[
                const SizedBox(width: TixSpace.s2),
                Text(
                  context.times.ago(at),
                  style: TextStyle(fontSize: TixText.xs2, color: t.muted),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A row's sentence with the actor's name and the record pressable.
class _Sentence extends StatefulWidget {
  const _Sentence({
    required this.text,
    required this.actor,
    required this.subject,
    required this.onActor,
    required this.onSubject,
  });

  final String text;
  final String actor;
  final String subject;
  final VoidCallback? onActor;
  final VoidCallback onSubject;

  @override
  State<_Sentence> createState() => _SentenceState();
}

class _SentenceState extends State<_Sentence> {
  final _actorTap = TapGestureRecognizer();
  final _subjectTap = TapGestureRecognizer();

  @override
  void dispose() {
    _actorTap.dispose();
    _subjectTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    _actorTap.onTap = widget.onActor;
    _subjectTap.onTap = widget.onSubject;
    final text = widget.text;
    final spans = <InlineSpan>[];
    var rest = text;
    final actor = widget.actor;
    if (actor.isNotEmpty && rest.startsWith(actor)) {
      spans.add(
        TextSpan(
          text: actor,
          recognizer: widget.onActor == null ? null : _actorTap,
          style: TextStyle(fontWeight: FontWeight.w600, color: t.ink),
        ),
      );
      rest = rest.substring(actor.length);
    }
    final subject = widget.subject;
    final at = subject.isEmpty ? -1 : rest.indexOf(subject);
    if (at >= 0) {
      spans
        ..add(TextSpan(text: rest.substring(0, at)))
        ..add(
          TextSpan(
            text: subject,
            recognizer: _subjectTap,
            style: TextStyle(color: t.accent, fontWeight: FontWeight.w500),
          ),
        )
        ..add(TextSpan(text: rest.substring(at + subject.length)));
    } else {
      spans.add(TextSpan(text: rest));
    }
    return Text.rich(
      TextSpan(children: spans),
      style: TextStyle(fontSize: TixText.sm, color: t.ink, height: 1.4),
    );
  }
}
