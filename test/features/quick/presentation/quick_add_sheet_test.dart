// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/quick/quick_add.dart';
import 'package:tix_mobile/src/data/models/task.dart';
import 'package:tix_mobile/src/features/quick/application/quick.dart';
import 'package:tix_mobile/src/features/quick/presentation/quick_add_sheet.dart';

import '../../../data/repositories/tasks_repository_quick_test.dart'
    show realRows;
import '../../../helpers/app.dart';
import '../../../helpers/fake_tix.dart';

void main() {
  late FakeTix server;
  late List<Task?> closed;
  late ProviderContainer container;

  setUp(() {
    server = FakeTix()..previews.addAll(realRows);
    closed = [];
  });

  Future<void> pump(
    WidgetTester tester, {
    Size size = phone,
    String text = '',
    String? project,
  }) async {
    final stores = signedInStores();
    container = await pumpScreen(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: TextButton(
              key: const Key('open'),
              onPressed: () async => closed.add(
                await showGlobalQuickAdd(
                  context,
                  draft: QuickAddDraft(text: text, project: project),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
      size: size,
      overrides: [
        ...fakeOverrides(
          server,
          settings: stores.settings,
          secrets: stores.secrets,
        ),
        previewDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  Finder line() => find.byKey(const Key('quickAdd.line'));

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(line(), text);
    await tester.pump();
    await tester.pumpAndSettle();
  }

  Finder chip(String kind, String value) => find.byWidgetPredicate(
    (w) => w is QuickChip && w.kind == kind && w.value == value,
  );

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: the preview shows what the server made of it', (
      tester,
    ) async {
      await pump(tester, size: size);
      await type(tester, 'Fix login !high #auth #ui @tom due:fri status:doing');
      expect(server.previewedLines.last, contains('@tom'));
      expect(chip('title', 'Fix login'), findsOneWidget);
      expect(chip('priority', 'high'), findsOneWidget);
      expect(chip('tag', 'auth'), findsOneWidget);
      expect(chip('tag', 'ui'), findsOneWidget);
      expect(chip('assignee', '@tom'), findsOneWidget);
      expect(chip('due', 'Fri, Nov 13'), findsOneWidget);
      expect(chip('status', 'doing'), findsOneWidget);
    });
  }

  testWidgets('a status the workflow starts tasks in is not marked', (
    tester,
  ) async {
    await pump(tester);
    await type(tester, 'Fix login !high #auth #ui @tom due:fri status:doing');
    expect(tester.widget<QuickChip>(chip('status', 'doing')).unknown, isFalse);
    expect(find.byKey(const Key('quickAdd.statusRefused')), findsNothing);
  });

  for (final MapEntry(key: width, value: size) in widths.entries) {
    testWidgets('$width: a status create_in leaves out is marked and the '
        'starting states named', (tester) async {
      final def = server.workflow['definition']! as Map<String, Object?>;
      server.workflow = {
        ...server.workflow,
        'definition': {
          ...def,
          'create_in': ['todo'],
        },
      };
      await pump(tester, size: size);
      await type(tester, 'Fix login !high #auth #ui @tom due:fri status:doing');
      expect(tester.widget<QuickChip>(chip('status', 'doing')).unknown, isTrue);
      expect(
        find.descendant(
          of: find.byKey(const Key('quickAdd.statusRefused')),
          matching: find.text(
            'New tasks in this project cannot start in doing; they start '
            'in To do.',
          ),
        ),
        findsOneWidget,
      );
    });
  }

  testWidgets('a create the server refuses for its state says why', (
    tester,
  ) async {
    const reason =
        'a new task cannot start in "doing": this project\'s workflow starts '
        'new tasks in todo';
    server.createRefusal = {
      'error': {
        'code': 'invalid',
        'message': reason,
        'details': {'field': 'status'},
      },
    };
    await pump(tester);
    await type(tester, 'Ship it status:doing');
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(find.textContaining(reason), findsOneWidget);
    expect(closed, isEmpty);
  });

  testWidgets('a line the server would refuse says why and can still be '
      'sent', (tester) async {
    await pump(tester);
    await type(tester, 'Fix login !high @nobody');
    expect(find.byType(QuickChip), findsNothing);
    final refusal = find.byKey(const Key('quickAdd.refusal'));
    expect(
      find.descendant(
        of: refusal,
        matching: find.textContaining('"nobody" is not a tix actor'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(
      server.requestsTo('/api/v1/tasks').single.body['title'],
      'Fix login !high @nobody',
    );
  });

  testWidgets('the project starts as the one asked for and the line goes '
      'there with parse', (tester) async {
    await pump(tester, project: 'web', text: 'Ship it\n!high');
    expect(
      find.descendant(
        of: find.byKey(const Key('quickAdd.project')),
        matching: find.text('web'),
      ),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(line()).controller!.text, 'Ship it !high');
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(server.requestsTo('/api/v1/tasks').single.body, {
      'title': 'Ship it !high',
      'project_ref': 'web',
      'parse': true,
    });
    expect(closed.single!.ref, 'web-1');
    expect(line(), findsNothing);
  });

  Finder picked(String text) => find.descendant(
    of: find.byKey(const Key('quickAdd.project')),
    matching: find.text(text),
  );

  testWidgets('a project asked for stays chosen over the last one used, even '
      'when the loaded list lacks it', (tester) async {
    await pump(tester, project: 'mobile');
    await container
        .read(recentQuickValuesProvider.notifier)
        .remember(project: 'web');
    await tester.pumpAndSettle();
    expect(picked('mobile'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quickAdd.project')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('quickAdd.project.mobile')),
        matching: find.byWidgetPredicate(
          (w) => w is ProjectOption && w.selected,
        ),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('quickAdd.project.mobile')).last);
    await tester.pumpAndSettle();
    await type(tester, 'Ship it');
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(
      server.requestsTo('/api/v1/tasks').single.body['project_ref'],
      'mobile',
    );
  });

  testWidgets('with no project asked for it starts in the last one used, and '
      'the picker changes it', (tester) async {
    await pump(tester);
    await container
        .read(recentQuickValuesProvider.notifier)
        .remember(project: 'web');
    await tester.pumpAndSettle();
    expect(picked('Web'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quickAdd.project')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quickAdd.project.infra')).last);
    await tester.pumpAndSettle();
    await type(tester, 'Ship it');
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(
      server.requestsTo('/api/v1/tasks').single.body['project_ref'],
      'infra',
    );
  });

  testWidgets('the picker offers starred projects first', (tester) async {
    server
      ..keepsProjectStars = true
      ..projectStars.add('web');
    await pump(tester, project: 'infra');
    await tester.tap(find.byKey(const Key('quickAdd.project')));
    await tester.pumpAndSettle();
    double top(String key) =>
        tester.getTopLeft(find.byKey(Key('quickAdd.project.$key'))).dy;
    expect(top('web'), lessThan(top('infra')));
    expect(find.byKey(const Key('projectOption.web.star')), findsOneWidget);
    expect(find.byKey(const Key('projectOption.infra.star')), findsNothing);
  });

  testWidgets('a tag completes the word under the cursor', (tester) async {
    await pump(tester);
    await type(tester, 'Fix #au');
    final suggestions = find.byKey(const Key('quickAdd.suggestions'));
    await tester.tap(
      find.descendant(
        of: suggestions,
        matching: find.byKey(const Key('quickAdd.suggest.auth')),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(line()).controller!.text, 'Fix #auth ');
  });

  testWidgets('a person completes by handle or name', (tester) async {
    await pump(tester);
    await type(tester, 'Fix @Ra');
    await tester.tap(find.byKey(const Key('quickAdd.suggest.raj')));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(line()).controller!.text, 'Fix @raj ');
  });

  testWidgets('a status completes from the project workflow', (tester) async {
    await pump(tester, project: 'infra');
    await type(tester, 'Fix status:do');
    final suggestions = find.byKey(const Key('quickAdd.suggestions'));
    expect(
      find.descendant(
        of: suggestions,
        matching: find.text('status:doing · Doing'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('quickAdd.suggest.status:doing')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(line()).controller!.text,
      'Fix status:doing ',
    );
  });

  testWidgets('status completions keep to the states create_in names', (
    tester,
  ) async {
    final def = server.workflow['definition']! as Map<String, Object?>;
    server.workflow = {
      ...server.workflow,
      'definition': {
        ...def,
        'create_in': ['todo', 'doing'],
      },
    };
    await pump(tester, project: 'infra');
    await type(tester, 'Fix status:');
    final suggestions = find.byKey(const Key('quickAdd.suggestions'));
    Finder suggest(String state) => find.descendant(
      of: suggestions,
      matching: find.byKey(Key('quickAdd.suggest.status:$state')),
    );
    expect(suggest('todo'), findsOneWidget);
    expect(suggest('doing'), findsOneWidget);
    expect(suggest('done'), findsNothing);
    expect(suggest('blocked'), findsNothing);
  });

  testWidgets('status completions follow the default project with none '
      'picked', (tester) async {
    await pump(tester);
    await type(tester, 'Fix status:bl');
    expect(
      find.descendant(
        of: find.byKey(const Key('quickAdd.suggestions')),
        matching: find.byKey(const Key('quickAdd.suggest.status:blocked')),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a project moves to the picker and leaves the line', (
    tester,
  ) async {
    await pump(tester, project: 'infra');
    await type(tester, 'Fix +we now');
    final field = tester.widget<TextField>(line());
    field.controller!.selection = const TextSelection.collapsed(offset: 7);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quickAdd.suggest.web')));
    await tester.pumpAndSettle();
    expect(field.controller!.text, 'Fix now');
    expect(
      find.descendant(
        of: find.byKey(const Key('quickAdd.project')),
        matching: find.text('web'),
      ),
      findsOneWidget,
    );
    expect(server.previewedLines.last, 'Fix now');
    expect(
      server.requestsTo('/tasks/import').last.uri.path,
      '/api/v1/projects/web/tasks/import',
    );
  });

  testWidgets('add another keeps the sheet open for the next line', (
    tester,
  ) async {
    await pump(tester, project: 'infra');
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('quickAdd.another')),
        matching: find.byType(Switch),
      ),
    );
    await tester.pumpAndSettle();
    for (final l in ['One', 'Two']) {
      await type(tester, l);
      await tester.tap(find.byKey(const Key('quickAdd.submit')));
      await tester.pumpAndSettle();
    }
    expect(server.requestsTo('/api/v1/tasks').map((r) => r.body['title']), [
      'One',
      'Two',
    ]);
    expect(line(), findsOneWidget);
    expect(tester.widget<TextField>(line()).controller!.text, isEmpty);
    expect(
      find.descendant(
        of: find.byKey(const Key('quickAdd.added')),
        matching: find.text('Created infra-4'),
      ),
      findsOneWidget,
    );
    expect(closed, isEmpty);
  });

  testWidgets('without a network the line becomes a draft to sync later', (
    tester,
  ) async {
    await pump(tester, project: 'infra');
    await type(tester, 'Offline line');
    server.offline = true;
    await tester.tap(find.byKey(const Key('quickAdd.submit')));
    await tester.pumpAndSettle();
    expect(closed.single!.ref, 'infra-draft1');
    expect(closed.single!.title, 'Offline line');
    expect(
      server.requestsTo('/api/v1/tasks').where((r) => r.method == 'POST'),
      hasLength(1),
    );
  });

  testWidgets('a template creates a task in one tap', (tester) async {
    server.addTemplate('weekly', project: 'infra', title: 'Review', uses: 2);
    await pump(tester);
    await tester.tap(find.byKey(const Key('quickAdd.template.weekly')));
    await tester.pumpAndSettle();
    expect(server.requestsTo('/use'), hasLength(1));
    expect(closed.single!.title, 'Review');
  });

  testWidgets('a refused preview turns previews off and says so', (
    tester,
  ) async {
    server.importForbidden = true;
    await pump(tester, project: 'infra');
    await type(tester, 'One');
    await type(tester, 'Two');
    expect(server.previewedLines, ['One']);
    expect(find.textContaining('cannot preview'), findsOneWidget);
  });
}
