// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/features/tasks/application/task_detail.dart';

/// The actions the access sheet asks about, as `access.explain` names them;
/// the empty one is reading.
const explainActions = [
  '',
  'update',
  'transition',
  'claim',
  'comment.write',
  'delete',
  'level',
];

/// Opens "Who can see this?" for the task [taskRef], asking about [action]
/// first: reading when empty.
Future<void> showAccessSheet(
  BuildContext context, {
  required String taskRef,
  String action = '',
}) => showTixSheet<void>(
  context,
  builder: (_) => AccessSheet(taskRef: taskRef, action: action),
);

/// Whether a refusal of [error] can be explained: a `403` while the tenant
/// has access levels or visibility modes on.
bool explainable(WidgetRef ref, Object error) =>
    error is TixException &&
    error.kind == TixErrorKind.forbidden &&
    (ref.read(currentAccessProvider).value?.explainOn ?? false);

/// Shows the refusal [error] of [action] on [taskRef] in a danger toast,
/// with Why? opening the access sheet when [explainable].
void showRefusal(
  BuildContext context,
  WidgetRef ref,
  Object error, {
  required String taskRef,
  required String action,
}) {
  final l10n = context.l10n;
  final why = explainable(ref, error);
  showTixToast(
    context,
    errorMessage(l10n, error),
    tone: TixTone.danger,
    actionLabel: why ? l10n.explainWhy : null,
    onAction: why
        ? () => showAccessSheet(context, taskRef: taskRef, action: action)
        : null,
  );
}

/// Whether the reader may read or change one task, and why: tix's access
/// explanation as a verdict, the refusal with what would change it, and
/// every factor in the order the decision read them.
class AccessSheet extends ConsumerStatefulWidget {
  /// Explains [action] on [taskRef].
  const AccessSheet({required this.taskRef, this.action = '', super.key});

  /// The task.
  final String taskRef;

  /// The action asked about first; empty for reading.
  final String action;

  @override
  ConsumerState<AccessSheet> createState() => _AccessSheetState();
}

class _AccessSheetState extends ConsumerState<AccessSheet> {
  late String _action = explainActions.contains(widget.action)
      ? widget.action
      : '';

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final levels = ref.watch(currentAccessProvider).value?.levelsOn ?? false;
    final provider = accessExplanationProvider(widget.taskRef, _action);
    final answer = ref.watch(provider);
    return TixSheetBody(
      title: _action.isEmpty ? l10n.explainWhoCanSee : l10n.explainWhyCant,
      actions: [
        TixButton.quiet(
          key: const Key('explain.close'),
          label: l10n.close,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.explainIntro, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: TixSpace.s3),
          TixFieldLabel(l10n.explainAction),
          const SizedBox(height: TixSpace.s1),
          TixChoices<String>(
            key: const Key('explain.actions'),
            choices: [
              for (final a in explainActions)
                if (a != 'level' || levels)
                  TixChoice(a, explainActionLabel(l10n, a)),
            ],
            selected: _action,
            onSelected: (a) => setState(() => _action = a),
          ),
          const SizedBox(height: TixSpace.s4),
          switch (answer) {
            AsyncData(:final value) => ExplanationView(
              explanation: value,
              question: _question(value),
            ),
            AsyncError(:final error) => ErrorState(
              error: error,
              compact: true,
              onRetry: () => ref.invalidate(provider),
            ),
            _ => const SkeletonList(rows: 3, leading: false, inline: true),
          },
        ],
      ),
    );
  }

  String _question(AccessExplanation e) {
    final action = e.action.isEmpty ? _action : e.action;
    final target = e.target?.ref.isNotEmpty ?? false
        ? e.target!.ref
        : widget.taskRef;
    return '${action.isEmpty ? 'task.read' : action} $target';
  }
}

/// What asking about [action] reads as.
String explainActionLabel(AppLocalizations l10n, String action) =>
    switch (action) {
      'update' => l10n.explainActionUpdate,
      'transition' => l10n.explainActionTransition,
      'claim' => l10n.explainActionClaim,
      'comment.write' => l10n.explainActionComment,
      'delete' => l10n.explainActionDelete,
      'level' => l10n.explainActionLevel,
      _ => l10n.explainActionRead,
    };

/// One access explanation drawn: the verdict and the question, who it was
/// explained as, the refusal and its fix, then the factors.
class ExplanationView extends StatelessWidget {
  /// Draws [explanation], which answered [question].
  const ExplanationView({
    required this.explanation,
    required this.question,
    super.key,
  });

  /// The server's answer.
  final AccessExplanation explanation;

  /// What was asked, such as `task.read ops-3`.
  final String question;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final e = explanation;
    final verdict =
        TixVerdict.parse(e.verdict) ??
        (e.allowed ? TixVerdict.allowed : TixVerdict.refused);
    final refusal = e.refusal;
    final credential = e.subject?.credential ?? '';
    return Column(
      key: const Key('explain.answer'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        VerdictHeading(verdict: verdict, question: question),
        if (credential.isNotEmpty) ...[
          const SizedBox(height: TixSpace.s1),
          Text(
            l10n.explainedAs(credential),
            key: const Key('explain.credential'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        if (verdict != TixVerdict.allowed && refusal != null) ...[
          const SizedBox(height: TixSpace.s3),
          RefusalBlock(
            factor: refusal.factor,
            summary: refusal.summary,
            fix: refusal.fix,
          ),
        ],
        if (e.factors.isNotEmpty) ...[
          const SizedBox(height: TixSpace.s4),
          Text(
            l10n.explainFactors,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: TixSpace.s1),
          for (final (i, f) in e.factors.indexed)
            FactorRow(
              key: Key('factor.$i.${f.factor}'),
              name: f.factor,
              outcome: TixFactorOutcome.parse(f.outcome),
              summary: f.summary,
              source: f.source,
            ),
        ],
      ],
    );
  }
}
