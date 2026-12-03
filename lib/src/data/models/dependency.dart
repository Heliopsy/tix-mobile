// SPDX-License-Identifier: AGPL-3.0-or-later

/// A task's dependencies as tix reports them: the edges a task waits on,
/// the open ones a finishing move leaves behind, and the graph around it.
library;

import 'package:meta/meta.dart';
import 'package:tix_mobile/src/data/api/gen/models.gen.dart';

export 'package:tix_mobile/src/data/api/gen/models.gen.dart'
    show
        Dependency,
        DependencyEdge,
        DependencyGraph,
        DependencyNode,
        OpenDependency,
        StateCategory;

/// A move that put a task in a finishing state while it still waits on
/// open work. The move stands; this is what to tell the person.
@immutable
class StillWaiting {
  /// [ref] is now in [status] and still waits on [open].
  const StillWaiting({
    required this.ref,
    required this.status,
    required this.open,
  });

  /// The task that moved.
  final String ref;

  /// The state it moved to.
  final String status;

  /// The dependencies still open, as the server named them.
  final List<OpenDependency> open;

  /// The open dependencies as tix's CLI and web name them, such as
  /// "infra-2 (todo), infra-5 (doing)".
  String get openList =>
      [for (final d in open) '${d.ref} (${d.status})'].join(', ');

  @override
  bool operator ==(Object other) =>
      other is StillWaiting &&
      other.ref == ref &&
      other.status == status &&
      other.openList == openList;

  @override
  int get hashCode => Object.hash(ref, status, openList);
}

/// What a move's answer says about open dependencies.
extension TaskStillWaiting on Task {
  /// The notice this answer to a move carries, or null when it carries none.
  StillWaiting? get stillWaiting => openDependencies.isEmpty
      ? null
      : StillWaiting(ref: ref, status: status, open: openDependencies);
}

/// What one task of a bulk move says about open dependencies.
extension BulkStillWaiting on BulkOutcome {
  /// The notice for a task moved to [status], or null when it carries none.
  StillWaiting? stillWaitingAt(String status) =>
      !applied || openDependencies.isEmpty
      ? null
      : StillWaiting(ref: ref, status: status, open: openDependencies);
}

/// The graph around one task, placed in columns: what it waits on to the
/// left, the task itself, what waits on it to the right.
@immutable
class DependencyLayout {
  /// Places [graph]'s nodes by their layer, each column ordered as the
  /// server sent it.
  factory DependencyLayout.of(DependencyGraph graph) {
    final byLayer = <int, List<DependencyNode>>{};
    for (final n in graph.nodes) {
      (byLayer[n.layer] ??= []).add(n);
    }
    final layers = byLayer.keys.toList()..sort();
    final refs = {for (final n in graph.nodes) n.ref};
    return DependencyLayout._(
      root: graph.root,
      columns: [for (final l in layers) byLayer[l]!],
      edges: [
        for (final e in graph.edges)
          if (refs.contains(e.task) && refs.contains(e.dependsOn)) e,
      ],
      truncated: graph.truncated,
    );
  }

  const DependencyLayout._({
    required this.root,
    required this.columns,
    required this.edges,
    required this.truncated,
  });

  /// The reference of the task the graph was asked about.
  final String root;

  /// The nodes, one list per layer, leftmost first.
  final List<List<DependencyNode>> columns;

  /// The edges between drawn nodes.
  final List<DependencyEdge> edges;

  /// Whether the server cut the graph short.
  final bool truncated;

  /// Whether nothing waits on the task and it waits on nothing.
  bool get alone => columns.fold(0, (n, c) => n + c.length) <= 1;

  /// The (column, row) of the node [ref], or null when it is not drawn.
  (int, int)? cellOf(String ref) {
    for (var c = 0; c < columns.length; c++) {
      final r = columns[c].indexWhere((n) => n.ref == ref);
      if (r >= 0) return (c, r);
    }
    return null;
  }

  /// The most nodes any column holds.
  int get tallest => columns.fold(0, (m, c) => c.length > m ? c.length : m);

  /// The node [ref], or null.
  DependencyNode? node(String ref) {
    for (final c in columns) {
      for (final n in c) {
        if (n.ref == ref) return n;
      }
    }
    return null;
  }
}
