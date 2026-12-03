// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:tix_mobile/src/data/models/bulk.dart';
import 'package:tix_mobile/src/data/models/dependency.dart';
import 'package:tix_mobile/src/data/models/task.dart';

void main() {
  const open = [
    OpenDependency(ref: 'infra-2', title: 'Rotate keys', status: 'todo'),
    OpenDependency(ref: 'infra-5', title: 'Renew cert', status: 'doing'),
  ];

  group('StillWaiting', () {
    test('names the open dependencies as tix does', () {
      const w = StillWaiting(ref: 'infra-1', status: 'done', open: open);
      expect(w.openList, 'infra-2 (todo), infra-5 (doing)');
    });

    test('a move answer without open dependencies says nothing', () {
      expect(
        const Task(id: 'i', ref: 'infra-1', status: 'done').stillWaiting,
        isNull,
      );
      final w = const Task(
        id: 'i',
        ref: 'infra-1',
        status: 'done',
        openDependencies: open,
      ).stillWaiting!;
      expect((w.ref, w.status, w.open.length), ('infra-1', 'done', 2));
    });

    test('a bulk outcome says it only when it was applied', () {
      const applied = BulkOutcome(
        ref: 'infra-1',
        applied: true,
        openDependencies: open,
      );
      expect(applied.stillWaitingAt('done')!.status, 'done');
      expect(
        const BulkOutcome(
          ref: 'infra-1',
          openDependencies: open,
        ).stillWaitingAt('done'),
        isNull,
      );
      expect(
        const BulkOutcome(ref: 'infra-1', applied: true).stillWaitingAt('done'),
        isNull,
      );
    });
  });

  group('DependencyLayout', () {
    const graph = DependencyGraph(
      root: 'web-4',
      nodes: [
        DependencyNode(ref: 'web-5', layer: 1),
        DependencyNode(ref: 'infra-1', layer: -2),
        DependencyNode(ref: 'web-4'),
        DependencyNode(ref: 'infra-2', layer: -1),
        DependencyNode(ref: 'ops-3', layer: -1),
      ],
      edges: [
        DependencyEdge(task: 'infra-2', dependsOn: 'infra-1'),
        DependencyEdge(task: 'web-4', dependsOn: 'infra-2'),
        DependencyEdge(task: 'web-4', dependsOn: 'gone-9'),
      ],
      truncated: true,
    );

    test('places nodes in columns by layer, upstream first', () {
      final l = DependencyLayout.of(graph);
      expect(
        [
          for (final c in l.columns) [for (final n in c) n.ref],
        ],
        [
          ['infra-1'],
          ['infra-2', 'ops-3'],
          ['web-4'],
          ['web-5'],
        ],
      );
      expect(l.cellOf('web-4'), (2, 0));
      expect(l.cellOf('ops-3'), (1, 1));
      expect(l.cellOf('nope'), isNull);
      expect(l.tallest, 2);
      expect(l.node('web-5')!.layer, 1);
      expect(l.truncated, isTrue);
      expect(l.alone, isFalse);
    });

    test('drops edges to tasks that are not drawn', () {
      final l = DependencyLayout.of(graph);
      expect(l.edges.map((e) => e.dependsOn), ['infra-1', 'infra-2']);
    });

    test('a task with no dependencies either way stands alone', () {
      final l = DependencyLayout.of(
        const DependencyGraph(
          root: 'web-4',
          nodes: [DependencyNode(ref: 'web-4')],
        ),
      );
      expect(l.alone, isTrue);
      expect(DependencyLayout.of(const DependencyGraph()).alone, isTrue);
    });
  });
}
