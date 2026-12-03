// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/components/marks.dart';
import 'package:tix_mobile/src/core/design/theme.dart';
import 'package:tix_mobile/src/core/design/tokens.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/data/models/dependency.dart';

/// The category a graph node's state is drawn in: the workflow's, else a
/// guess from its key, and done for a finished task the guess cannot place.
StatusCategory dependencyNodeCategory(DependencyNode node) =>
    switch (node.category) {
      StateCategory.todo => StatusCategory.todo,
      StateCategory.inProgress => StatusCategory.inProgress,
      StateCategory.blocked => StatusCategory.blocked,
      StateCategory.waiting => StatusCategory.waiting,
      StateCategory.done => StatusCategory.done,
      StateCategory.cancelled => StatusCategory.cancelled,
      null => switch (StatusCategory.guess(node.status)) {
        StatusCategory.unknown when node.finished => StatusCategory.done,
        final guessed => guessed,
      },
    };

/// A task's dependency graph drawn left to right: what it waits on in the
/// columns before it, the task itself highlighted, what waits on it after.
/// An arrow runs from a task to the one waiting on it. Pans and zooms when
/// the graph is larger than its box, starting with the task in view;
/// [onOpen] opens a node's task.
class TixDependencyGraph extends StatefulWidget {
  /// Draws [layout].
  const TixDependencyGraph({required this.layout, this.onOpen, super.key});

  /// The placed graph.
  final DependencyLayout layout;

  /// Opens the task of a tapped node, by reference.
  final ValueChanged<String>? onOpen;

  /// A node's width.
  static const double nodeWidth = TixSpace.s7 * 4;

  /// The gap between two columns, where the arrows run.
  static const double columnGap = TixSpace.s7;

  /// The gap between two nodes of a column.
  static const double rowGap = TixSpace.s3;

  @override
  State<TixDependencyGraph> createState() => _TixDependencyGraphState();
}

class _TixDependencyGraphState extends State<TixDependencyGraph> {
  final _view = TransformationController();
  bool _placed = false;

  static const double nodeWidth = TixDependencyGraph.nodeWidth;
  static const double columnGap = TixDependencyGraph.columnGap;
  static const double rowGap = TixDependencyGraph.rowGap;

  DependencyLayout get layout => widget.layout;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _place(double viewport, double rootCentre) {
    if (_placed) return;
    _placed = true;
    final shift = viewport / 2 - rootCentre;
    if (shift < 0) _view.value = Matrix4.translationValues(shift, 0, 0);
  }

  @override
  Widget build(BuildContext context) {
    final onOpen = widget.onOpen;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final nodeHeight = TixSpace.s7 * 1.75 * math.max(1, scale);
    final columns = layout.columns.length;
    final tallest = layout.tallest;
    final width = columns * nodeWidth + math.max(0, columns - 1) * columnGap;
    final height = tallest * nodeHeight + math.max(0, tallest - 1) * rowGap;
    Rect rect(int c, int r) {
      final count = layout.columns[c].length;
      final top = (tallest - count) * (nodeHeight + rowGap) / 2;
      return Rect.fromLTWH(
        c * (nodeWidth + columnGap),
        top + r * (nodeHeight + rowGap),
        nodeWidth,
        nodeHeight,
      );
    }

    final t = context.tix;
    final root = layout.cellOf(layout.root);
    return LayoutBuilder(
      builder: (context, box) {
        if (root != null && box.hasBoundedWidth) {
          _place(box.maxWidth, TixSpace.s4 + rect(root.$1, root.$2).center.dx);
        }
        return _viewer(t, width, height, rect, onOpen);
      },
    );
  }

  Widget _viewer(
    TixTokens t,
    double width,
    double height,
    Rect Function(int, int) rect,
    ValueChanged<String>? onOpen,
  ) {
    final columns = layout.columns.length;
    return InteractiveViewer(
      transformationController: _view,
      constrained: false,
      minScale: 0.3,
      maxScale: 3,
      boundaryMargin: const EdgeInsets.all(TixSpace.s7),
      child: Padding(
        padding: const EdgeInsets.all(TixSpace.s4),
        child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            children: [
              Positioned.fill(
                child: ExcludeSemantics(
                  child: CustomPaint(
                    painter: _Arrows(
                      [
                        for (final e in layout.edges)
                          if ((
                                layout.cellOf(e.dependsOn),
                                layout.cellOf(e.task),
                              )
                              case ((final a, final b)?, (final c, final d)?))
                            (
                              rect(a, b),
                              rect(c, d),
                              e.task == layout.root ||
                                  e.dependsOn == layout.root,
                            ),
                      ],
                      line: t.lineStrong,
                      root: t.accent,
                    ),
                  ),
                ),
              ),
              for (var c = 0; c < columns; c++)
                for (var r = 0; r < layout.columns[c].length; r++)
                  Positioned.fromRect(
                    rect: rect(c, r),
                    child: _Node(
                      node: layout.columns[c][r],
                      root: layout.columns[c][r].ref == layout.root,
                      onOpen: onOpen,
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.node, required this.root, this.onOpen});

  final DependencyNode node;
  final bool root;
  final ValueChanged<String>? onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final open = onOpen;
    return Semantics(
      button: open != null,
      selected: root,
      label: [
        node.ref,
        node.title,
        node.status,
        if (node.blocked && !node.finished) l10n.dependencyGraphWaiting,
      ].where((s) => s.isNotEmpty).join(', '),
      excludeSemantics: true,
      child: Material(
        key: Key('graph.node.${node.ref}'),
        color: root ? t.accentSoft : t.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TixRadius.md),
          side: BorderSide(
            color: root ? t.accent : t.line,
            width: root ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open == null ? null : () => open(node.ref),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: TixSpace.s2,
              vertical: TixSpace.s1,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        node.ref,
                        style: tixMono(context),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: TixSpace.s1),
                    Flexible(
                      child: StatusPill(
                        label: node.status,
                        category: dependencyNodeCategory(node),
                      ),
                    ),
                  ],
                ),
                Text(
                  node.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: small?.copyWith(
                    color: t.ink,
                    decoration: node.finished
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                if (node.blocked && !node.finished)
                  Text(
                    l10n.dependencyGraphWaiting,
                    maxLines: 1,
                    style: small?.copyWith(color: t.warn),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Arrows from the right edge of a task to the left edge of the one that
/// waits on it; those touching the root in [root], the rest in [line].
class _Arrows extends CustomPainter {
  _Arrows(this.edges, {required this.line, required this.root});

  final List<(Rect, Rect, bool)> edges;
  final Color line;
  final Color root;

  static const double _head = TixSpace.s2;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (from, to, onRoot) in edges) {
      final paint = Paint()
        ..color = onRoot ? root : line
        ..strokeWidth = onRoot ? 2 : 1.5
        ..style = PaintingStyle.stroke;
      final a = from.centerRight;
      final b = to.centerLeft;
      final bend = (b.dx - a.dx).abs() / 2;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx + bend, a.dy, b.dx - bend, b.dy, b.dx, b.dy);
      canvas
        ..drawPath(path, paint)
        ..drawPath(
          Path()
            ..moveTo(b.dx - _head, b.dy - _head / 2)
            ..lineTo(b.dx, b.dy)
            ..lineTo(b.dx - _head, b.dy + _head / 2),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_Arrows old) =>
      old.line != line || old.root != root || !listEquals(old.edges, edges);
}
