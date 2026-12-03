// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/features/tasks/presentation/dependency_graph_screen.dart';

import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;

  setUp(() {
    server = FakeTix();
    server.tasks['infra']!.add(taskJson('infra-3', title: 'Ship it'));
    // infra-1 waits on infra-2; infra-3 waits on infra-1.
    server.deps['id-infra-1'] = ['id-infra-2'];
    server.deps['id-infra-3'] = ['id-infra-1'];
  });

  Future<void> pump(
    WidgetTester tester, {
    String ref = 'infra-1',
    Size size = phone,
    bool settle = true,
  }) {
    final stores = signedInStores();
    return pumpScreen(
      tester,
      DependencyGraphScreen(taskRef: ref),
      size: size,
      settle: settle,
      overrides: fakeOverrides(
        server,
        settings: stores.settings,
        secrets: stores.secrets,
      ),
    );
  }

  Finder node(String ref) => find.byKey(Key('graph.node.$ref'));

  testWidgets('loads, then draws upstream left and downstream right', (
    tester,
  ) async {
    await pump(tester, settle: false);
    expect(find.byType(SkeletonList), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Dependency graph of infra-1'), findsOneWidget);
    final up = tester.getCenter(node('infra-2')).dx;
    final root = tester.getCenter(node('infra-1')).dx;
    final down = tester.getCenter(node('infra-3')).dx;
    expect(up < root && root < down, isTrue);
    expect(find.byKey(const Key('graph.truncated')), findsNothing);
  });

  testWidgets('the root is in view, marked as selected', (tester) async {
    await pump(tester);
    final box = tester.getRect(find.byKey(const Key('graph.canvas')));
    expect(box.contains(tester.getCenter(node('infra-1'))), isTrue);
    expect(
      tester.getSemantics(node('infra-1')),
      isSemantics(label: 'infra-1, Fix login, todo, waiting', isSelected: true),
    );
  });

  testWidgets('lists every edge in words, each opening its task', (
    tester,
  ) async {
    await pump(tester);
    final edge = find.byKey(const Key('graph.edge.infra-1.infra-2'));
    await tester.scrollUntilVisible(
      find.byKey(const Key('graph.edge.infra-3.infra-1')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(
        of: edge,
        matching: find.text('infra-1 waits on infra-2'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const Key('graph.edge.infra-3.infra-1')), findsOneWidget);
    await tester.tap(edge);
    await tester.pumpAndSettle();
    expect(find.text('route:/projects/infra/tasks/infra-2'), findsOneWidget);
  });

  testWidgets('a tapped node opens its task', (tester) async {
    await pump(tester, size: desktop);
    await tester.tap(node('infra-3'));
    await tester.pumpAndSettle();
    expect(find.text('route:/projects/infra/tasks/infra-3'), findsOneWidget);
  });

  testWidgets('a graph the server cut short says so', (tester) async {
    server.graphs['infra-1'] = {
      'root': 'infra-1',
      'nodes': [
        {'ref': 'infra-1', 'title': 'A task', 'status': 'todo', 'layer': 0},
        {'ref': 'infra-2', 'title': 'Up', 'status': 'done', 'layer': -1},
      ],
      'edges': [
        {'task': 'infra-1', 'depends_on': 'infra-2'},
      ],
      'truncated': true,
    };
    await pump(tester);
    expect(find.byKey(const Key('graph.truncated')), findsOneWidget);
    expect(node('infra-3'), findsNothing);
  });

  testWidgets('a task with no dependencies either way says so', (tester) async {
    server.deps.clear();
    await pump(tester);
    expect(find.byKey(const Key('graph.alone')), findsOneWidget);
    expect(find.byKey(const Key('graph.canvas')), findsNothing);
  });

  testWidgets('a refusal offers a retry', (tester) async {
    await pump(tester, ref: 'nope-9');
    expect(find.byKey(const Key('error.retry')), findsOneWidget);
  });
}
