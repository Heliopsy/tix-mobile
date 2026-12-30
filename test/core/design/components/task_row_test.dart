// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/data/models/task.dart';

import '../../../helpers/app.dart';
import '../../../helpers/design.dart';

void main() {
  final task = Task(
    id: 't1',
    ref: 'ops-7',
    title: 'Shed load instead of falling over',
    status: 'doing',
    priority: 2,
    tags: const ['a', 'b', 'c', 'd', 'e'],
    dueAt: fixedNow.subtract(const Duration(days: 30)),
  );
  const facts = TaskFacts(
    projectKey: 'ops',
    projectColour: 'amber',
    assigneeHandle: 'raj',
  );

  Finder inRow(Finder f) =>
      find.descendant(of: find.byType(TaskRow), matching: f);

  testWidgets('a wide row shows every marking, two tags and a count', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      TaskRow(task: task, facts: facts, now: fixedNow, onTap: () {}),
      size: desktop,
    );
    for (final text in ['doing', 'high', '@raj', 'ops', 'overdue', 'ops-7']) {
      expect(inRow(find.text(text)), findsOneWidget, reason: text);
    }
    expect(inRow(find.byType(TagChip)), findsNWidgets(2));
    expect(inRow(find.text('+3')), findsOneWidget);
  });

  testWidgets('a task blocked by a dependency is marked in danger red', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      TaskRow(task: task.copyWith(blocked: true), onTap: () {}),
    );
    final icon = tester.widget<Icon>(
      inRow(find.byIcon(Icons.hourglass_bottom)),
    );
    expect(icon.color, TixTokens.light.danger);
  });

  group('marks', () {
    final marked = task.copyWith(
      claimedByActorId: 'a1',
      leaseExpiresAt: fixedNow.add(const Duration(hours: 1)),
      blocked: true,
      waitingOn: const ['aicp-12'],
      recurrence: 'every week',
      checklist: const Checklist(done: 3, total: 5),
    );
    const holder = TaskFacts(holderHandle: 'atlas');

    Finder inCard(Finder f) =>
        find.descendant(of: find.byType(TaskCard), matching: f);

    testWidgets('a row and a card say who holds the claim, what the task '
        'waits on, its repeat and its checklist', (tester) async {
      await pumpComponent(
        tester,
        ListView(
          children: [
            TaskRow(task: marked, facts: holder, now: fixedNow, onTap: () {}),
            TaskCard(task: marked, facts: holder, now: fixedNow, onTap: () {}),
          ],
        ),
        size: desktop,
      );
      for (final scope in [inRow, inCard]) {
        for (final text in [
          'held · @atlas',
          'waiting on aicp-12',
          'every week',
          '3/5',
        ]) {
          expect(scope(find.text(text)), findsOneWidget, reason: text);
        }
      }
    });

    testWidgets('a claim that ran out says how long ago and how many claims', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        TaskRow(
          task: task.copyWith(
            leaseExpiredAt: fixedNow.subtract(const Duration(hours: 3)),
            leaseExpiredByActorId: 'a1',
            claimCount: 4,
          ),
          facts: holder,
          now: fixedNow,
          onTap: () {},
        ),
      );
      expect(
        inRow(find.text('claim expired · 3 h ago · 4 claims')),
        findsOneWidget,
      );
      expect(inRow(find.byKey(const Key('mark.held'))), findsNothing);
    });

    testWidgets('a single claim that ran out leaves the count off', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        TaskRow(
          task: task.copyWith(
            leaseExpiredAt: fixedNow.subtract(const Duration(minutes: 20)),
            claimCount: 1,
          ),
          now: fixedNow,
          onTap: () {},
        ),
      );
      expect(inRow(find.text('claim expired · 20 min ago')), findsOneWidget);
    });

    testWidgets('a lapse older than a day and a lease past its end show '
        'nothing', (tester) async {
      await pumpComponent(
        tester,
        TaskRow(
          task: task.copyWith(
            claimedByActorId: 'a1',
            leaseExpiresAt: fixedNow.subtract(const Duration(minutes: 1)),
            leaseExpiredAt: fixedNow.subtract(const Duration(hours: 25)),
          ),
          now: fixedNow,
          onTap: () {},
        ),
      );
      expect(inRow(find.byKey(const Key('mark.held'))), findsNothing);
      expect(inRow(find.byKey(const Key('mark.expired'))), findsNothing);
    });

    testWidgets('waiting on several tasks counts them; tapping opens the '
        'first', (tester) async {
      String? opened;
      await pumpComponent(
        tester,
        TaskRow(
          task: task.copyWith(
            blocked: true,
            waitingOn: const ['aicp-12', 'aicp-14'],
          ),
          now: fixedNow,
          onTap: () {},
          onOpenRef: (r) => opened = r,
        ),
      );
      await tester.tap(inRow(find.text('waiting on 2 tasks')));
      expect(opened, 'aicp-12');
    });

    testWidgets('a finished checklist is drawn in the ok colour', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        TaskRow(
          task: task.copyWith(checklist: const Checklist(done: 5, total: 5)),
          now: fixedNow,
          onTap: () {},
        ),
      );
      final text = tester.widget<Text>(inRow(find.text('5/5')));
      expect(text.style?.color, TixTokens.light.ok);
    });
  });

  testWidgets('a narrow row leaves the tags off', (tester) async {
    await pumpComponent(
      tester,
      TaskRow(task: task, facts: facts, now: fixedNow, onTap: () {}),
    );
    expect(inRow(find.byType(TagChip)), findsNothing);
    expect(inRow(find.text('doing')), findsOneWidget);
  });

  testWidgets('the tick completes and reads as a checkbox', (tester) async {
    final semantics = tester.ensureSemantics();
    var toggled = 0;
    await pumpComponent(
      tester,
      TaskRow(task: task, onTap: () {}, onToggleDone: () => toggled++),
    );
    expect(
      tester.getSemantics(find.byType(TaskCheck)),
      isSemantics(
        label: 'Mark done',
        isChecked: false,
        hasCheckedState: true,
        isButton: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(TaskCheck));
    expect(toggled, 1);
    semantics.dispose();
  });

  testWidgets('select mode draws a checkbox and a muted, inert tick', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    var toggled = 0;
    final picks = <bool>[];
    await pumpComponent(
      tester,
      TaskRow(
        task: task,
        onTap: () {},
        picked: false,
        onPicked: picks.add,
        onToggleDone: () => toggled++,
        onMore: () {},
      ),
    );
    expect(find.byType(TaskPick), findsOneWidget);
    expect(tester.widget<TaskCheck>(find.byType(TaskCheck)).inert, isTrue);
    expect(find.byKey(const Key('row.more')), findsNothing);
    expect(find.bySemanticsLabel('Mark done'), findsNothing);
    expect(
      tester.getSemantics(find.byType(Checkbox)),
      isSemantics(
        label: 'Select',
        isChecked: false,
        hasCheckedState: true,
        hasTapAction: true,
      ),
    );
    await tester.tap(find.byType(TaskCheck), warnIfMissed: false);
    expect(toggled, 0);
    await tester.tap(find.byType(Checkbox));
    expect(picks, [true]);
    semantics.dispose();
  });

  testWidgets('the dots open the menu, a long press does its own thing', (
    tester,
  ) async {
    var menu = 0;
    var pressed = 0;
    await pumpComponent(
      tester,
      TaskRow(
        task: task,
        onTap: () {},
        onLongPress: () => pressed++,
        onMore: () => menu++,
      ),
    );
    await tester.tap(find.byKey(const Key('row.more')));
    await tester.longPress(find.text(task.title));
    expect((menu, pressed), (1, 1));
  });

  testWidgets('a done task is ticked and has no due mark', (tester) async {
    await pumpComponent(
      tester,
      TaskRow(
        task: task.copyWith(status: 'done'),
        now: fixedNow,
        onTap: () {},
        onToggleDone: () {},
      ),
    );
    expect(tester.widget<TaskCheck>(find.byType(TaskCheck)).done, isTrue);
    expect(find.text('overdue'), findsNothing);
  });

  group('ticking', () {
    Widget toggling({required bool reduced, bool startDone = false}) {
      var done = startDone;
      return StatefulBuilder(
        builder: (context, setState) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: TaskRow(
            task: task.copyWith(status: done ? 'done' : 'doing'),
            onTap: () {},
            onToggleDone: () => setState(() => done = !done),
          ),
        ),
      );
    }

    Finder strike() => find.byKey(const Key('row.strike'));

    TextDecoration? decoration(WidgetTester tester) =>
        tester.widget<Text>(find.text(task.title)).style?.decoration;

    Color? fill(WidgetTester tester) {
      final box = tester.widget<Container>(
        find.byKey(const Key('check.circle')),
      );
      return (box.decoration! as BoxDecoration).color;
    }

    testWidgets('fills the tick, sweeps the strike-through and settles', (
      tester,
    ) async {
      final haptics = <Object?>[];
      final messenger = tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'HapticFeedback.vibrate') {
            haptics.add(call.arguments);
          }
          return null;
        });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpComponent(tester, toggling(reduced: false));
      final ok = tester.element(find.byType(TaskRow)).tix.ok;
      await tester.tap(find.byType(TaskCheck));
      await tester.pump();
      await tester.pump(TixMotion.fast * 0.5);
      expect(fill(tester), isNot(ok));
      await tester.pump(TixMotion.settle * 0.5);
      expect(strike(), findsOneWidget);
      expect(decoration(tester), isNull);
      await tester.pumpAndSettle();
      expect(strike(), findsNothing);
      expect(decoration(tester), TextDecoration.lineThrough);
      expect(fill(tester), ok);
      expect(haptics, ['HapticFeedbackType.lightImpact']);
    });

    testWidgets('unticking plays it backwards', (tester) async {
      await pumpComponent(tester, toggling(reduced: false, startDone: true));
      expect(decoration(tester), TextDecoration.lineThrough);
      await tester.tap(find.byType(TaskCheck));
      await tester.pump();
      await tester.pump(TixMotion.settle * 0.5);
      expect(strike(), findsOneWidget);
      await tester.pumpAndSettle();
      expect(strike(), findsNothing);
      expect(decoration(tester), isNull);
      expect(fill(tester), Colors.transparent);
    });

    testWidgets('with reduced motion the change is instant', (tester) async {
      await pumpComponent(tester, toggling(reduced: true));
      await tester.tap(find.byType(TaskCheck));
      await tester.pump();
      expect(strike(), findsNothing);
      expect(decoration(tester), TextDecoration.lineThrough);
      expect(fill(tester), tester.element(find.byType(TaskRow)).tix.ok);
      await tester.pump(TixMotion.settle * 0.5);
      expect(strike(), findsNothing);
      expect(decoration(tester), TextDecoration.lineThrough);
    });

    Color? wash(WidgetTester tester) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byType(TaskRow),
                matching: find.byType(Material),
              )
              .first,
        )
        .color;

    testWidgets('the wash always fades, whatever arrives mid-tick', (
      tester,
    ) async {
      var shown = task;
      late StateSetter set;
      await pumpComponent(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return TaskRow(task: shown, onTap: () {});
          },
        ),
      );
      set(() => shown = task.copyWith(status: 'done'));
      await tester.pump();
      await tester.pump(TixMotion.settle * 0.3);
      expect(wash(tester), isNot(Colors.transparent));
      set(() => shown = task.copyWith(status: 'done', title: 'Server copy'));
      await tester.pump(TixMotion.settle * 0.3);
      set(() => shown = task);
      await tester.pump(TixMotion.settle * 0.2);
      set(() => shown = task.copyWith(status: 'done'));
      await tester.pumpAndSettle();
      expect(tester.hasRunningAnimations, isFalse);
      expect(wash(tester), Colors.transparent);
    });

    testWidgets('a done status learned late does not wash the row', (
      tester,
    ) async {
      final shipped = task.copyWith(status: 'shipped');
      var facts = const TaskFacts();
      late StateSetter set;
      await pumpComponent(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return TaskRow(task: shipped, facts: facts, onTap: () {});
          },
        ),
      );
      expect(decoration(tester), isNull);
      set(() => facts = const TaskFacts(statusCategory: StatusCategory.done));
      await tester.pump();
      await tester.pump(TixMotion.settle * 0.5);
      expect(strike(), findsNothing);
      expect(wash(tester), Colors.transparent);
      expect(decoration(tester), TextDecoration.lineThrough);
    });

    testWidgets('a row drawn done does not animate', (tester) async {
      await pumpComponent(tester, toggling(reduced: false, startDone: true));
      expect(tester.hasRunningAnimations, isFalse);
      expect(strike(), findsNothing);
    });
  });

  testWidgets('the row opens the task', (tester) async {
    var opened = 0;
    await pumpComponent(tester, TaskRow(task: task, onTap: () => opened++));
    await tester.tap(find.text(task.title));
    expect(opened, 1);
  });

  for (final locale in textLocales) {
    for (final MapEntry(key: width, value: size) in widths.entries) {
      testWidgets('$width, $locale: twice the text size still fits', (
        tester,
      ) async {
        await pumpComponent(
          tester,
          ListView(
            children: [
              TaskRow(task: task, facts: facts, now: fixedNow, onTap: () {}),
              TaskCard(task: task, facts: facts, now: fixedNow, onTap: () {}),
              TaskRow(
                task: task.copyWith(
                  leaseExpiredAt: fixedNow.subtract(const Duration(hours: 3)),
                  claimCount: 4,
                  blocked: true,
                  waitingOn: const ['aicp-12', 'aicp-14'],
                  recurrence: 'every 2 weeks on mon,thu',
                  checklist: const Checklist(done: 3, total: 5),
                ),
                facts: facts,
                now: fixedNow,
                onTap: () {},
              ),
            ],
          ),
          size: size,
          textScale: 2,
          locale: locale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('access level', () {
    Future<void> row(WidgetTester tester, String level, bool shown) =>
        pumpComponent(
          tester,
          TaskRow(
            task: task.copyWith(level: level),
            facts: TaskFacts(projectKey: 'ops', showLevel: shown),
            now: fixedNow,
            onTap: () {},
          ),
        );

    testWidgets('is not marked while the tenant has levels off', (
      tester,
    ) async {
      await row(tester, 'restricted', false);
      expect(inRow(find.byType(LevelMark)), findsNothing);
    });

    testWidgets('marks a level above public, and never public', (tester) async {
      await row(tester, 'confidential', true);
      expect(
        inRow(find.byKey(const Key('mark.level.confidential'))),
        findsOneWidget,
      );
      await row(tester, 'public', true);
      expect(inRow(find.byType(LevelMark)), findsNothing);
    });
  });
}
