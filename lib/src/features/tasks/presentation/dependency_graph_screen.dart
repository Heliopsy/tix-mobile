// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/features/tasks/application/task_detail.dart';

/// The dependency graph around one task: what it waits on to the left, what
/// waits on it to the right, and the same edges as a list beneath.
class DependencyGraphScreen extends ConsumerWidget {
  /// The graph around [taskRef].
  const DependencyGraphScreen({required this.taskRef, super.key});

  /// The task the graph is asked about.
  final String taskRef;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = taskDependencyGraphProvider(taskRef);
    final graph = ref.watch(provider);
    void open(String other) =>
        unawaited(context.push(Routes.task(projectKeyOf(other), other)));
    return TixPage(
      title: l10n.dependencyGraphTitle(taskRef),
      body: switch (graph) {
        AsyncData(:final value) => _Graph(layout: value, onOpen: open),
        AsyncError(:final error) => ErrorState(
          error: error,
          onRetry: () => ref.invalidate(provider),
        ),
        _ => const SkeletonList(rows: 4, leading: false),
      },
    );
  }
}

class _Graph extends StatelessWidget {
  const _Graph({required this.layout, required this.onOpen});

  final DependencyLayout layout;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final muted = TextStyle(color: context.tix.muted);
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: TixSpace.s4),
      children: [
        Text(l10n.dependencyGraphInfo, style: muted),
        const SizedBox(height: TixSpace.s3),
        if (layout.truncated) ...[
          TixNotice(
            l10n.dependencyGraphTruncated,
            key: const Key('graph.truncated'),
            tone: TixNoticeTone.warn,
          ),
          const SizedBox(height: TixSpace.s3),
        ],
        if (layout.alone)
          EmptyState(
            key: const Key('graph.alone'),
            title: l10n.dependencyGraphAlone,
            icon: Icons.account_tree_outlined,
          )
        else ...[
          LayoutBuilder(
            builder: (context, box) => SizedBox(
              height: MediaQuery.sizeOf(context).height * 0.6,
              width: box.maxWidth,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: context.tix.line),
                  borderRadius: BorderRadius.circular(TixRadius.lg),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(TixRadius.lg),
                  child: TixDependencyGraph(
                    key: const Key('graph.canvas'),
                    layout: layout,
                    onOpen: onOpen,
                  ),
                ),
              ),
            ),
          ),
          SectionHeader(
            title: l10n.dependencyGraphEdges,
            padding: const EdgeInsets.only(
              top: TixSpace.s5,
              bottom: TixSpace.s2,
            ),
          ),
          for (final e in layout.edges)
            _EdgeRow(
              key: Key('graph.edge.${e.task}.${e.dependsOn}'),
              text: l10n.dependencyGraphEdge(e.task, e.dependsOn),
              onTap: () => onOpen(e.dependsOn),
            ),
        ],
      ],
    );
  }
}

class _EdgeRow extends StatelessWidget {
  const _EdgeRow({required this.text, required this.onTap, super.key});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: TixSize.target),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(text),
      ),
    ),
  );
}
