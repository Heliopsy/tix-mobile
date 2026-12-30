// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/clock/clock.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/offline/outbox.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/core/session/project_rights.dart';
import 'package:tix_mobile/src/data/models/task.dart';
import 'package:tix_mobile/src/data/models/task_patch.dart';
import 'package:tix_mobile/src/data/models/workflow.dart';
import 'package:tix_mobile/src/features/tasks/application/listing.dart';
import 'package:tix_mobile/src/features/tasks/application/task_detail.dart'
    show projectKeyOf;
import 'package:tix_mobile/src/features/tasks/application/tasks.dart';
import 'package:tix_mobile/src/features/tasks/presentation/detail/editors.dart';
import 'package:tix_mobile/src/features/tasks/presentation/task_share.dart';

/// The design system's category for a workflow category key.
StatusCategory statusCategoryOf(String? category) => switch (category) {
  'todo' => StatusCategory.todo,
  'in_progress' => StatusCategory.inProgress,
  'blocked' => StatusCategory.blocked,
  'waiting' => StatusCategory.waiting,
  'done' => StatusCategory.done,
  'cancelled' => StatusCategory.cancelled,
  _ => StatusCategory.unknown,
};

/// What a row or card shows about [task] beyond itself.
TaskFacts factsFor(
  Task task,
  TaskIndex? context, {
  String handle = '',
  String holder = '',
  bool showProject = true,
  bool showLevel = false,
  SyncMarkKind? sync,
}) {
  final project = context?.projectOf(task);
  final category = context?.categoryOf(task);
  return TaskFacts(
    projectKey: showProject ? project?.key ?? '' : '',
    projectColour: project?.color ?? '',
    projectIcon: showProject ? project?.icon ?? '' : '',
    projectIconName: showProject ? project?.iconName ?? '' : '',
    projectIconImage: showProject ? project?.iconImage ?? '' : '',
    assigneeHandle: handle,
    holderHandle: holder,
    statusCategory: category == null ? null : statusCategoryOf(category),
    sync: sync,
    showLevel: showLevel,
  );
}

/// Whether rows mark access levels: the tenant has them on.
bool levelsShown(WidgetRef ref) =>
    ref.watch(currentAccessProvider.select((a) => a.value?.levelsOn ?? false));

/// What the outbox says about [task], for its row or card.
SyncMarkKind? syncMarkOf(WidgetRef ref, Task task) {
  if (isDraftRef(task.ref)) return SyncMarkKind.draft;
  return ref.watch(unsyncedRefsProvider.select((r) => r.contains(task.ref)))
      ? SyncMarkKind.unsynced
      : null;
}

/// The handle of [task]'s assignee, once looked up.
String assigneeHandle(WidgetRef ref, Task task) => task.assigneeActorId.isEmpty
    ? ''
    : ref.watch(actorProvider(task.assigneeActorId)).value?.handle ?? '';

/// The handle of whoever holds [task]'s claim, or let it run out last,
/// once looked up.
String holderHandle(WidgetRef ref, Task task) {
  final id = task.claimedByActorId.isNotEmpty
      ? task.claimedByActorId
      : task.leaseExpiredByActorId;
  return id.isEmpty ? '' : ref.watch(actorProvider(id)).value?.handle ?? '';
}

/// Opens the task [taskRef] from a mark on another task's row or card.
void openTaskRef(BuildContext context, String taskRef) =>
    unawaited(context.push(Routes.task(projectKeyOf(taskRef), taskRef)));

/// Quick actions on one task in one listing: each changes the screen at
/// once, sends, rolls back on refusal and offers Undo.
class TaskQuickActions {
  /// Acts on rows of the listing for [query].
  TaskQuickActions(this.context, this.ref, this.query);

  /// Where toasts show.
  final BuildContext context;

  /// The provider container.
  final WidgetRef ref;

  /// The listing the task is drawn in.
  final TaskQuery query;

  TaskListing get _listing => ref.read(taskListingProvider(query).notifier);

  TaskIndex? get _context => ref.read(taskContextProvider).value;

  String _describe(Object e) => errorMessage(context.l10n, e);

  String? _stillWaits(StillWaiting? waits) =>
      waits == null ? null : stillWaitsMessage(context.l10n, waits);

  /// Whether [task] is finished.
  bool isDone(Task task) => _context?.isFinished(task) ?? isTaskDone(task);

  /// What [task]'s tick does for this reader: one route, a menu of them,
  /// or why it offers none. Before the reader's scopes are known the
  /// server is left to decide.
  TickPlan tickPlan(Task task) {
    final workflow = _context?.workflowOf(task);
    if (workflow == null) {
      return TickPlan.locked(TickLock.noWorkflow, reopen: isDone(task));
    }
    final access = ref.read(currentAccessProvider).value;
    final rights = rightsFor(task);
    return workflow.tickPlan(
      task.status,
      (s) => rights != null && ProjectRights.governs(s.value)
          ? rights.has(s.value)
          : access?.has(s) ?? true,
      blocked: task.blocked,
    );
  }

  /// What the reader may do in [task]'s project: the role the project list
  /// gives, or the project's own read. Null before the reader's access is
  /// known, when the server is left to decide.
  ProjectRights? rightsFor(Task task) {
    final access = ref.read(currentAccessProvider).value;
    if (access == null) return null;
    final key = projectKeyOf(task.ref);
    final project = _context?.project(key);
    return project != null
        ? ProjectRights.of(project, access)
        : ref.read(projectRightsNowProvider(key));
  }

  /// Completes [task], or reopens it when finished, along the route its
  /// workflow offers; asks which when several lead there, and says why when
  /// none does.
  Future<void> toggleDone(Task task) async {
    final l10n = context.l10n;
    final plan = tickPlan(task);
    if (plan.locked) {
      await showTickLocked(context, task.ref, plan);
      return;
    }
    final route = plan.choose
        ? await pickTickRoute(context, task.ref, plan)
        : plan.routes.single;
    if (route == null || !context.mounted) return;
    final reopen = plan.reopen;
    final target = route.to.id;
    final now = ref.read(clockProvider)();
    StillWaiting? waits;
    final change = _listing.change(
      task.copyWith(status: target, completedAt: reopen ? null : now),
      send: () async => waits = plan.choose && route.multiHop
          ? await _listing.sendRoute(task.ref, route.keys)
          : await _listing.sendMove(task.ref, target),
      reverse: () => _listing.sendMove(task.ref, task.status),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: reopen
          ? l10n.boardReopened(task.ref)
          : l10n.boardCompleted(task.ref),
      notice: () => _stillWaits(waits),
      undo: change.undo,
    );
  }

  /// Moves [task] to the state [to].
  Future<void> move(Task task, WorkflowState to) async {
    if (to.id == task.status) return;
    unawaited(TixHaptics.confirm());
    StillWaiting? waits;
    final change = _listing.change(
      task.copyWith(status: to.id),
      send: () async => waits = await _listing.sendMove(task.ref, to.id),
      reverse: () => _listing.sendMove(task.ref, task.status),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: context.l10n.boardMoved(task.ref, to.name),
      notice: () => _stillWaits(waits),
      undo: change.undo,
    );
  }

  /// Stars [task], or takes its star off.
  Future<void> toggleStar(Task task) async {
    final l10n = context.l10n;
    final starred = !task.starred;
    final change = _listing.change(
      task.copyWith(starred: starred),
      send: () => _listing.sendStar(task.ref, starred: starred),
      reverse: () => _listing.sendStar(task.ref, starred: !starred),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: starred
          ? l10n.boardStarred(task.ref)
          : l10n.boardUnstarred(task.ref),
      undo: change.undo,
    );
  }

  /// Asks until when, then snoozes [task]; or wakes it.
  Future<void> snooze(Task task) async {
    final now = ref.read(clockProvider)();
    final until = await pickSnooze(context, task, now);
    if (until == null || !context.mounted) return;
    final l10n = context.l10n;
    final wake = until == wakeNow;
    await runOptimistic(
      context,
      apply: () =>
          _listing.apply([task.copyWith(snoozedUntil: wake ? null : until)]),
      rollback: () => _listing.apply([task]),
      commit: () => _listing.sendSnooze(task.ref, wake ? null : until),
      describe: _describe,
      success: wake ? l10n.boardWoken(task.ref) : l10n.boardSnoozed(task.ref),
      undo: () => _listing.sendSnooze(task.ref, task.snoozedUntil),
    );
  }

  /// Assigns [task] to the reader.
  Future<void> assignToMe(Task task) async {
    final l10n = context.l10n;
    final String me;
    try {
      me = (await ref.read(meProvider.future)).id;
    } on Object catch (e) {
      if (context.mounted) {
        showTixToast(context, _describe(e), tone: TixTone.danger);
      }
      return;
    }
    if (!context.mounted || task.assigneeActorId == me) return;
    final change = _listing.change(
      task.copyWith(assigneeActorId: me),
      send: () => _listing.sendAssign(task.ref, me),
      reverse: () => _listing.sendAssign(task.ref, task.assigneeActorId),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: l10n.boardAssignedToMe(task.ref),
      undo: change.undo,
    );
  }

  /// Asks whom to give [task] to, anyone in the tenant or nobody.
  Future<void> pickAssignee(Task task) async {
    final l10n = context.l10n;
    final picked = await pickActor(
      context,
      current: task.assigneeActorId,
      title: l10n.assign,
    );
    if (picked == null ||
        picked.value == task.assigneeActorId ||
        !context.mounted) {
      return;
    }
    final to = picked.value;
    final change = _listing.change(
      task.copyWith(assigneeActorId: to),
      send: () => _listing.sendAssign(task.ref, to),
      reverse: () => _listing.sendAssign(task.ref, task.assigneeActorId),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: l10n.boardAssigned(task.ref),
      undo: change.undo,
    );
  }

  /// Asks for a priority and gives it to [task].
  Future<void> setPriority(Task task) async {
    final p = await pickPriority(context, task.priority);
    if (p == null || p == task.priority || !context.mounted) return;
    await _patch(
      task,
      TaskPatch.priority(p),
      context.l10n.boardPrioritySet(task.ref),
    );
  }

  /// Asks for a due date and sets it on [task], or clears it.
  Future<void> setDue(Task task) async {
    final picked = await pickDue(context, ref, current: task.dueAt);
    if (picked == null || picked.value == task.dueAt || !context.mounted) {
      return;
    }
    final l10n = context.l10n;
    await _patch(
      task,
      TaskPatch.due(picked.value),
      picked.value == null
          ? l10n.boardDueCleared(task.ref)
          : l10n.boardDueSet(task.ref),
    );
  }

  /// Asks for a tag and puts it on [task].
  Future<void> addTag(Task task) async {
    final name = await pickTag(context, task);
    if (name == null || !context.mounted) return;
    final has = task.tags.any((t) => t.toLowerCase() == name.toLowerCase());
    if (has) return;
    final change = _listing.change(
      task.copyWith(tags: [...task.tags, name]),
      send: () => _listing.sendTag(task.ref, name, add: true),
      reverse: () => _listing.sendTag(task.ref, name, add: false),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: context.l10n.boardTagged(task.ref, name),
      undo: change.undo,
    );
  }

  Future<void> _patch(Task task, TaskPatch patch, String success) async {
    final change = _listing.change(
      patch.applyTo(task),
      send: () => _listing.sendPatch(task, patch),
      reverse: () => _listing.sendPatch(task, patch.inverseFor(task)),
    );
    await runOptimistic(
      context,
      apply: change.apply,
      rollback: change.rollback,
      commit: change.commit,
      describe: _describe,
      success: success,
      undo: change.undo,
    );
  }

  /// Asks which state to move [task] to, among those its workflow reaches.
  Future<void> pickMove(Task task) async {
    final workflow = _context?.workflowOf(task);
    if (workflow == null) return;
    final reach = workflow.reachableFrom(task.status);
    final to = await showActionSheet<WorkflowState>(
      context,
      title: context.l10n.boardMoveTitle(task.ref),
      actions: [
        for (final s in workflow.states)
          if (reach.contains(s.id))
            TixSheetAction(
              key: Key('move.${s.id}'),
              value: s,
              label: s.name,
              icon: Icons.arrow_forward,
            ),
      ],
    );
    if (to != null && context.mounted) await move(task, to);
  }
}

/// Why a tick offers nothing, in the reader's language.
String tickLockReason(AppLocalizations l10n, TickPlan plan) =>
    switch (plan.lock) {
      TickLock.cannotMove => l10n.tickLockCannotMove,
      TickLock.noWorkflow => l10n.tickLockNoWorkflow,
      TickLock.noRoute =>
        plan.reopen ? l10n.tickLockNoRouteBack : l10n.tickLockNoRouteDone,
      TickLock.needsComment =>
        plan.reopen ? l10n.tickLockReopenComment : l10n.tickLockFinishComment,
      TickLock.needsDependencies =>
        plan.reopen
            ? l10n.tickLockReopenDependencies
            : l10n.tickLockFinishDependencies,
      TickLock.needsScope =>
        plan.reopen
            ? l10n.tickLockReopenScope(plan.scope)
            : l10n.tickLockFinishScope(plan.scope),
      null => '',
    };

/// Says why the tick of [taskRef] offers nothing.
Future<void> showTickLocked(
  BuildContext context,
  String taskRef,
  TickPlan plan,
) => showTixSheet<void>(
  context,
  builder: (context) {
    final l10n = context.l10n;
    return TixSheetBody(
      title: plan.reopen
          ? l10n.tickReopenTitle(taskRef)
          : l10n.tickCompleteTitle(taskRef),
      actions: [
        TixButton.quiet(
          key: const Key('tick.close'),
          label: l10n.close,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Text(
        l10n.tickLockedBody(tickLockReason(l10n, plan)),
        key: const Key('tick.why'),
      ),
    );
  },
);

/// Asks which of [plan]'s routes to take [taskRef] along. A route through
/// other states names them and its length, so the reader consents to the
/// whole journey.
Future<WorkflowRoute?> pickTickRoute(
  BuildContext context,
  String taskRef,
  TickPlan plan,
) {
  final l10n = context.l10n;
  return showActionSheet<WorkflowRoute>(
    context,
    title: plan.reopen
        ? l10n.tickReopenTitle(taskRef)
        : l10n.tickCompleteTitle(taskRef),
    actions: [
      for (final r in plan.routes)
        TixSheetAction(
          key: Key('tick.${r.value}'),
          value: r,
          label: r.multiHop
              ? '${r.to.name} · ${r.path} · ${l10n.tickSteps(r.hops)}'
              : r.to.name,
          icon: plan.reopen ? Icons.undo : Icons.check_circle_outline,
        ),
    ],
  );
}

/// What [pickSnooze] answers to wake a snoozed task.
final wakeNow = DateTime.utc(1970);

/// Asks until when [task] should sleep, measured from [now]: later today,
/// tomorrow morning, next week or a picked date and time; [wakeNow] when it
/// is snoozed and should wake.
Future<DateTime?> pickSnooze(BuildContext context, Task task, DateTime now) =>
    pickSnoozeTime(
      context,
      now,
      title: context.l10n.boardSnoozeTitle(task.ref),
      wake: (task.snoozedUntil?.isAfter(now) ?? false) ? wakeNow : null,
    );

/// The things a row's or card's menu offers.
enum TaskMenuItem {
  /// Open the task.
  open,

  /// Complete or reopen.
  done,

  /// Move to a state.
  move,

  /// Star or unstar.
  star,

  /// Snooze or wake.
  snooze,

  /// Assign to the reader.
  assignMe,

  /// Assign to anyone.
  assign,

  /// Change the priority.
  priority,

  /// Set or clear the due date.
  due,

  /// Add a tag.
  tag,

  /// Share it: Share…, Copy link, Copy as Markdown, Copy key and title.
  share,

  /// Pick for a bulk action.
  select,
}

/// Opens [task]'s menu and runs what is picked; [onOpen] opens the task and
/// [onSelect] picks it, when the screen can.
Future<void> showTaskMenu(
  BuildContext context,
  TaskQuickActions actions,
  Task task, {
  required VoidCallback onOpen,
  VoidCallback? onSelect,
}) async {
  final l10n = context.l10n;
  final done = actions.isDone(task);
  final rights = actions.rightsFor(task);
  final transition = rights?.canTransition ?? true;
  final write = rights?.canWrite ?? true;
  final item = await showActionSheet<TaskMenuItem>(
    context,
    title: '${task.ref}  ${task.title}',
    actions: [
      TixSheetAction(
        key: const Key('menu.open'),
        value: TaskMenuItem.open,
        label: l10n.boardOpen,
        icon: Icons.open_in_new,
      ),
      if (transition)
        TixSheetAction(
          key: const Key('menu.done'),
          value: TaskMenuItem.done,
          label: done ? l10n.reopen : l10n.complete,
          icon: done ? Icons.undo : Icons.check_circle_outline,
        ),
      if (transition)
        TixSheetAction(
          key: const Key('menu.move'),
          value: TaskMenuItem.move,
          label: l10n.boardMoveTo,
          icon: Icons.arrow_forward,
        ),
      TixSheetAction(
        key: const Key('menu.star'),
        value: TaskMenuItem.star,
        label: task.starred ? l10n.unstar : l10n.star,
        icon: task.starred ? Icons.star_outline : Icons.star,
      ),
      TixSheetAction(
        key: const Key('menu.snooze'),
        value: TaskMenuItem.snooze,
        label: l10n.snooze,
        icon: Icons.snooze,
      ),
      if (write)
        TixSheetAction(
          key: const Key('menu.assignMe'),
          value: TaskMenuItem.assignMe,
          label: l10n.boardAssignMe,
          icon: Icons.person_add_alt,
        ),
      if (write)
        TixSheetAction(
          key: const Key('menu.assign'),
          value: TaskMenuItem.assign,
          label: l10n.boardAssignTo,
          icon: Icons.people_outline,
        ),
      if (write)
        TixSheetAction(
          key: const Key('menu.priority'),
          value: TaskMenuItem.priority,
          label: l10n.boardPriorityTo,
          icon: Icons.flag_outlined,
        ),
      if (write)
        TixSheetAction(
          key: const Key('menu.due'),
          value: TaskMenuItem.due,
          label: l10n.boardDueTo,
          icon: Icons.event_outlined,
        ),
      if (write)
        TixSheetAction(
          key: const Key('menu.tag'),
          value: TaskMenuItem.tag,
          label: l10n.boardTagAdd,
          icon: Icons.sell_outlined,
        ),
      if (!isDraftRef(task.ref))
        TixSheetAction(
          key: const Key('menu.share'),
          value: TaskMenuItem.share,
          label: l10n.taskShare,
          icon: Icons.ios_share,
        ),
      if (onSelect != null)
        TixSheetAction(
          key: const Key('menu.select'),
          value: TaskMenuItem.select,
          label: l10n.bulkSelect,
          icon: Icons.check_box_outlined,
        ),
    ],
  );
  if (item == null || !context.mounted) return;
  switch (item) {
    case TaskMenuItem.open:
      onOpen();
    case TaskMenuItem.done:
      await actions.toggleDone(task);
    case TaskMenuItem.move:
      await actions.pickMove(task);
    case TaskMenuItem.star:
      await actions.toggleStar(task);
    case TaskMenuItem.snooze:
      await actions.snooze(task);
    case TaskMenuItem.assignMe:
      await actions.assignToMe(task);
    case TaskMenuItem.assign:
      await actions.pickAssignee(task);
    case TaskMenuItem.priority:
      await actions.setPriority(task);
    case TaskMenuItem.due:
      await actions.setDue(task);
    case TaskMenuItem.tag:
      await actions.addTag(task);
    case TaskMenuItem.share:
      await shareTask(context, actions.ref, task);
    case TaskMenuItem.select:
      onSelect?.call();
  }
}
