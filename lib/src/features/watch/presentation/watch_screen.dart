// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/events/events.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/l10n/via_label.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/core/time/times.dart';
import 'package:tix_mobile/src/core/widgets/actor_avatar.dart';
import 'package:tix_mobile/src/core/widgets/actor_link.dart';
import 'package:tix_mobile/src/core/widgets/copy_json.dart';
import 'package:tix_mobile/src/core/widgets/live_status.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/project.dart';
import 'package:tix_mobile/src/data/models/wire.dart';
import 'package:tix_mobile/src/features/watch/application/watch.dart';
import 'package:tix_mobile/src/features/watch/presentation/watch_summary.dart';

/// The type prefixes offered as one-tap filters.
const _quickTypes = ['task.*', 'comment.*', 'project.*'];

/// Live events: the tenant's domain events as they happen, newest first, as
/// `tix watch` and the terminal interface's Watch view show them.
class WatchScreen extends ConsumerWidget {
  /// Creates the screen.
  const WatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final feed = ref.watch(watchFeedProvider);
    final mode = ref.watch(liveStatusProvider).value?.mode;
    final notifier = ref.read(watchFeedProvider.notifier);
    void toggle() => feed.paused ? notifier.resume() : notifier.pause();
    final refused =
        mode == LiveMode.unavailable ||
        (feed.phase == WatchPhase.refused &&
            (feed.refusal?.credential ?? false));
    return CommandScope(
      commands: [
        TixCommand(
          id: 'watch.pause',
          label: feed.paused ? l10n.watchResume : l10n.watchPause,
          group: l10n.watchTitle,
          icon: feed.paused ? Icons.play_arrow : Icons.pause,
          shortcut: const SingleActivator(LogicalKeyboardKey.keyP),
          run: toggle,
        ),
      ],
      child: TixPage(
        title: l10n.watchTitle,
        subtitle: l10n.watchSubtitle,
        actions: [
          const LiveStatusIndicator(pulse: true),
          TixIconButton(
            key: const Key('watch.pause'),
            icon: feed.paused ? Icons.play_arrow : Icons.pause,
            tooltip: feed.paused ? l10n.watchResume : l10n.watchPause,
            onPressed: feed.phase == WatchPhase.idle || refused ? null : toggle,
          ),
          TixIconButton(
            key: const Key('watch.clearList'),
            icon: Icons.clear_all,
            tooltip: l10n.watchClear,
            onPressed: feed.events.isEmpty ? null : notifier.clear,
          ),
        ],
        body: switch (feed.phase) {
          WatchPhase.idle => EmptyState(
            icon: Icons.cloud_off,
            title: l10n.watchNoContext,
          ),
          _ when refused => _Refused(message: feed.refusal?.message ?? ''),
          _ => const _Feed(),
        },
      ),
    );
  }
}

class _Refused extends StatelessWidget {
  const _Refused({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return EmptyState(
      key: const Key('watch.refused'),
      icon: Icons.lock_outline,
      title: l10n.watchRefused,
      body: [
        l10n.watchRefusedBody,
        if (message.isNotEmpty) message,
      ].join('\n\n'),
      action: TixAction(
        key: const Key('watch.refused.instances'),
        label: l10n.instancesTitle,
        icon: Icons.dns_outlined,
        onPressed: () => context.go(Routes.instances),
      ),
    );
  }
}

class _Feed extends ConsumerWidget {
  const _Feed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final feed = ref.watch(watchFeedProvider);
    final query = ref.watch(watchFilterProvider);
    final shown = ref.watch(watchVisibleProvider);
    final held = ref.watch(watchHeldCountProvider);
    final mode = ref.watch(liveStatusProvider).value?.mode;
    final notifier = ref.read(watchFeedProvider.notifier);
    final projects = {
      for (final p in ref.watch(watchProjectsProvider).value ?? <Project>[])
        p.id: p,
    };
    final actors = ref.watch(watchActorsProvider).value ?? const {};
    void clearFilters() => ref
        .read(watchFilterProvider.notifier)
        .change((_) => const WatchQuery());
    final notices = <Widget>[
      if (feed.paused)
        _NoticeWithAction(
          key: const Key('watch.paused'),
          notice: TixNotice(
            held == 0 ? l10n.watchPaused : l10n.watchPausedNew(held),
          ),
          action: TixButton(
            key: const Key('watch.resume'),
            label: l10n.watchResume,
            icon: Icons.play_arrow,
            size: TixButtonSize.small,
            onPressed: notifier.resume,
          ),
        ),
      if (feed.phase == WatchPhase.refused && feed.refusal != null)
        _NoticeWithAction(
          key: const Key('watch.filterRefused'),
          notice: TixNotice(
            feed.refusal!.message.isEmpty
                ? feed.refusal!.code
                : feed.refusal!.message,
            title: l10n.watchFilterRefused,
            tone: TixNoticeTone.danger,
          ),
          action: TixButton(
            label: l10n.auditClear,
            size: TixButtonSize.small,
            onPressed: clearFilters,
          ),
        ),
      if (feed.phase == WatchPhase.unsupported)
        TixNotice(
          l10n.watchUnsupported,
          key: const Key('watch.unsupported'),
          tone: TixNoticeTone.warn,
        ),
      if (feed.expiredSince case final since?)
        _NoticeWithAction(
          key: const Key('watch.expired'),
          notice: TixNotice(l10n.watchExpired(since), tone: TixNoticeTone.warn),
          action: TixButton.quiet(
            label: l10n.watchDismiss,
            size: TixButtonSize.small,
            onPressed: notifier.dismissExpired,
          ),
        ),
      if (feed.missed)
        _NoticeWithAction(
          key: const Key('watch.missed'),
          notice: TixNotice(l10n.watchMissed),
          action: TixButton.quiet(
            label: l10n.watchDismiss,
            size: TixButtonSize.small,
            onPressed: notifier.dismissMissed,
          ),
        ),
    ];
    final Widget list;
    if (shown.isEmpty) {
      list = switch (mode) {
        LiveMode.offline => EmptyState(
          key: const Key('watch.offline'),
          icon: Icons.cloud_off,
          title: l10n.watchOffline,
          body: l10n.watchOfflineBody,
        ),
        _
            when feed.phase == WatchPhase.connecting ||
                mode == null ||
                mode == LiveMode.connecting =>
          EmptyState(
            key: const Key('watch.connecting'),
            icon: Icons.sync,
            title: l10n.watchConnecting,
          ),
        _ when feed.phase == WatchPhase.unsupported => const SizedBox.shrink(),
        _ when !query.isEmpty => EmptyState(
          key: const Key('watch.noMatch'),
          icon: Icons.filter_alt_off_outlined,
          title: l10n.watchNoMatch,
          body: l10n.watchNoMatchBody,
          action: TixAction(
            key: const Key('watch.noMatch.clear'),
            label: l10n.auditClear,
            onPressed: clearFilters,
          ),
        ),
        _ => EmptyState(
          key: const Key('watch.empty'),
          icon: Icons.show_chart,
          title: l10n.watchEmpty,
          body: l10n.watchEmptyBody,
        ),
      };
    } else {
      list = ListView.separated(
        key: const Key('watch.list'),
        itemCount: shown.length + (feed.full ? 1 : 0),
        separatorBuilder: (_, _) => Divider(height: 1, color: context.tix.line),
        itemBuilder: (context, i) {
          if (i == shown.length) {
            return Padding(
              padding: const EdgeInsets.all(TixSpace.s4),
              child: Text(
                l10n.watchKeeping(watchCap),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            );
          }
          final event = shown[i];
          return WatchRow(
            event: event,
            project: projects[event.projectId],
            actor: actors[event.actorId],
            onTap: () {
              final route = watchRoute(event);
              if (route == null) {
                unawaited(showWatchDetails(context, event, projects, actors));
              } else {
                unawaited(context.push(route));
              }
            },
            onDetails: () =>
                unawaited(showWatchDetails(context, event, projects, actors)),
          );
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Filters(projects: projects, actors: actors),
        for (final n in notices)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              TixSpace.s4,
              0,
              TixSpace.s4,
              TixSpace.s2,
            ),
            child: n,
          ),
        Expanded(child: list),
      ],
    );
  }
}

class _NoticeWithAction extends StatelessWidget {
  const _NoticeWithAction({
    required this.notice,
    required this.action,
    super.key,
  });

  final Widget notice;
  final Widget action;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      notice,
      const SizedBox(height: TixSpace.s1),
      Align(alignment: AlignmentDirectional.centerEnd, child: action),
    ],
  );
}

/// The actor [value] names, as the filter holds it: an id or a handle,
/// with or without its `@`.
Actor? _actorFor(Map<String, Actor> actors, String value) {
  if (actors[value] case final a?) return a;
  final handle = (value.startsWith('@') ? value.substring(1) : value)
      .toLowerCase();
  for (final a in actors.values) {
    if (a.handle.toLowerCase() == handle) return a;
  }
  return null;
}

/// The filter bar, drawn as Activity draws its own: a pill per term with a
/// remove button and Clear all, then Add filter, Replay and the type
/// quick filters.
class _Filters extends ConsumerWidget {
  const _Filters({required this.projects, required this.actors});

  final Map<String, Project> projects;
  final Map<String, Actor> actors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final q = ref.watch(watchFilterProvider);
    void set(WatchQuery next) =>
        ref.read(watchFilterProvider.notifier).change((_) => next);
    Future<void> replay() =>
        showTixSheet<void>(context, builder: (_) => const WatchReplaySheet());
    Widget projectPill(String id) {
      final p = projects[id];
      return TixTermPill(
        key: Key('watch.pill.project.$id'),
        name: l10n.activityKeyProject,
        value: p == null ? id : (p.name.isEmpty ? p.key : p.name),
        leading: p == null ? null : ProjectMark.of(p, size: 18),
        removeLabel: l10n.filterRemoveTerm(p?.key ?? id),
        onRemove: () => set(
          q.copyWith(projectIds: [...q.projectIds.where((x) => x != id)]),
        ),
      );
    }

    Widget actorPill(String who) {
      final a = _actorFor(actors, who);
      return TixTermPill(
        key: Key('watch.pill.actor.$who'),
        name: l10n.activityKeyPerson,
        value: a == null || a.displayName.trim().isEmpty
            ? who
            : a.displayName.trim(),
        leading: a == null
            ? null
            : ActorAvatar(
                actorId: a.id,
                label: a.displayName.isEmpty ? a.handle : a.displayName,
                digest: a.avatarImage,
                size: 18,
              ),
        removeLabel: l10n.filterRemoveTerm(who),
        onRemove: () =>
            set(q.copyWith(actors: [...q.actors.where((x) => x != who)])),
      );
    }

    final pills = <Widget>[
      for (final id in q.projectIds) projectPill(id),
      for (final type in q.types)
        TixTermPill(
          key: Key('watch.pill.type.$type'),
          name: l10n.watchType,
          value: type,
          removeLabel: l10n.filterRemoveTerm(type),
          onRemove: () =>
              set(q.copyWith(types: [...q.types.where((x) => x != type)])),
        ),
      for (final who in q.actors) actorPill(who),
      if (q.since case final since?)
        TixTermPill(
          key: const Key('watch.pill.since'),
          name: l10n.watchKeyReplay,
          value: l10n.watchFilterSince(since),
          flipLabel: l10n.watchReplay,
          onFlip: () => unawaited(replay()),
          removeLabel: l10n.filterRemoveTerm(l10n.watchFilterSince(since)),
          onRemove: () => set(q.copyWith(since: () => null)),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TixSpace.s4,
        TixSpace.s3,
        TixSpace.s4,
        TixSpace.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (pills.isNotEmpty) ...[
            Semantics(
              container: true,
              label: l10n.auditActive,
              child: Wrap(
                key: const Key('watch.filtering'),
                spacing: TixSpace.s1,
                runSpacing: TixSpace.s1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ...pills,
                  TixButton.quiet(
                    key: const Key('watch.clear'),
                    label: l10n.activityClearAll,
                    size: TixButtonSize.small,
                    onPressed: () => set(const WatchQuery()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: TixSpace.s2),
          ],
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                TixButton(
                  key: const Key('watch.add'),
                  label: l10n.activityAddFilter,
                  icon: Icons.add,
                  size: TixButtonSize.small,
                  onPressed: () => unawaited(
                    showTixSheet<void>(
                      context,
                      builder: (_) => const WatchAddFilter(),
                    ),
                  ),
                ),
                const SizedBox(width: TixSpace.s2),
                TixButton(
                  key: const Key('watch.replay'),
                  label: q.since == null
                      ? l10n.watchKeyReplay
                      : l10n.watchFilterSince(q.since!),
                  icon: Icons.history,
                  intent: q.since == null
                      ? TixButtonIntent.secondary
                      : TixButtonIntent.primary,
                  size: TixButtonSize.small,
                  onPressed: () => unawaited(replay()),
                ),
                for (final type in _quickTypes) ...[
                  const SizedBox(width: TixSpace.s2),
                  TixFilterChip(
                    key: Key('watch.type.$type'),
                    label: type,
                    selected: q.types.contains(type),
                    onSelected: (on) => set(
                      q.copyWith(
                        types: on
                            ? [...q.types, type]
                            : [...q.types.where((x) => x != type)],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One choice of Watch's Add filter.
class _Option {
  const _Option({
    required this.id,
    required this.label,
    required this.selected,
    required this.onTap,
    this.note = '',
    this.leading,
  });

  final String id;
  final String label;
  final String note;
  final Widget? leading;
  final bool selected;
  final VoidCallback onTap;

  bool matches(String q) =>
      q.isEmpty ||
      label.toLowerCase().contains(q) ||
      note.toLowerCase().contains(q);
}

/// Add filter for Watch: the people, projects and event types it can be
/// narrowed by, with a search over all of them, as Activity's sheet offers
/// them. Choosing an option adds it, or takes it out when it is in force.
/// What the search holds is offered as a type pattern, or as a handle when
/// it starts with `@`. Watch cannot exclude, so there is no exclude button.
class WatchAddFilter extends ConsumerStatefulWidget {
  /// The sheet.
  const WatchAddFilter({super.key});

  @override
  ConsumerState<WatchAddFilter> createState() => _WatchAddFilterState();
}

class _WatchAddFilterState extends ConsumerState<WatchAddFilter> {
  var _query = '';

  static final _typePattern = RegExp(r'^[a-z_]+(\.[a-z_]+)*(\.\*|\*)?$');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tix;
    final q = ref.watch(watchFilterProvider);
    final projects = ref.watch(watchProjectsProvider);
    final actors = ref.watch(watchActorsProvider).value ?? const {};
    final seen = ref.watch(
      watchFeedProvider.select(
        (f) => ({for (final e in f.events) e.type}.toList()..sort()).join(' '),
      ),
    );
    void set(WatchQuery next) =>
        ref.read(watchFilterProvider.notifier).change((_) => next);
    List<String> toggled(List<String> list, String v) =>
        list.contains(v) ? [...list.where((x) => x != v)] : [...list, v];
    final typed = _query.trim();
    final search = typed.toLowerCase();

    _Option actorOption(String value, {Actor? actor, String note = ''}) =>
        _Option(
          id: 'actor.$value',
          label: actor == null || actor.displayName.trim().isEmpty
              ? value
              : actor.displayName.trim(),
          note: actor == null || actor.handle.isEmpty
              ? note
              : '@${actor.handle}',
          leading: actor == null
              ? const Icon(Icons.person_outline, size: 18)
              : ActorAvatar(
                  actorId: actor.id,
                  label: actor.displayName.isEmpty
                      ? actor.handle
                      : actor.displayName,
                  digest: actor.avatarImage,
                  size: 22,
                ),
          selected: q.actors.contains(value),
          onTap: () => set(q.copyWith(actors: toggled(q.actors, value))),
        );
    _Option typeOption(String type, {String note = ''}) => _Option(
      id: 'type.$type',
      label: type,
      note: note,
      selected: q.types.contains(type),
      onTap: () => set(q.copyWith(types: toggled(q.types, type))),
    );

    final people = [
      for (final a in actors.values)
        actorOption(a.handle.isEmpty ? a.id : '@${a.handle}', actor: a),
      for (final v in q.actors)
        if (_actorFor(actors, v) == null) actorOption(v),
    ];
    if (typed.length > 1 &&
        typed.startsWith('@') &&
        !people.any((o) => o.id == 'actor.$typed') &&
        _actorFor(actors, typed) == null) {
      people.add(actorOption(typed, note: l10n.watchAsTyped));
    }
    final types = [
      for (final type in {
        ..._quickTypes,
        ...seen.split(' ').where((x) => x.isNotEmpty),
        ...q.types,
      })
        typeOption(type),
    ];
    if (_typePattern.hasMatch(typed) &&
        !types.any((o) => o.id == 'type.$typed')) {
      types.add(typeOption(typed, note: l10n.watchAsTyped));
    }
    final projectOptions = [
      for (final p in projects.value ?? const <Project>[])
        _Option(
          id: 'project.${p.key}',
          label: p.name.isEmpty ? p.key : p.name,
          note: p.key,
          leading: ProjectMark.of(p, size: 22),
          selected: q.projectIds.contains(p.id),
          onTap: () => set(q.copyWith(projectIds: toggled(q.projectIds, p.id))),
        ),
    ];
    final sections = [
      for (final (id, title, options) in [
        ('person', l10n.activityKeyPerson, people),
        ('project', l10n.activityKeyProject, projectOptions),
        ('type', l10n.watchType, types),
      ])
        if (options.where((o) => o.matches(search)).toList() case final kept
            when kept.isNotEmpty)
          (id, title, kept),
    ];
    return TixSheetBody(
      title: l10n.activityAddFilter,
      actions: [
        TixButton.primary(
          key: const Key('watch.add.done'),
          label: l10n.activityDone,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TixSearchField(
            fieldKey: const Key('watch.add.search'),
            hint: l10n.watchAddSearch,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: TixSpace.s1),
          Text(
            l10n.watchAddHelp,
            style: TextStyle(fontSize: TixText.xs, color: t.muted),
          ),
          if (projects.hasError) ...[
            const SizedBox(height: TixSpace.s2),
            ErrorState(
              error: projects.error!,
              compact: true,
              onRetry: () => ref.invalidate(watchProjectsProvider),
            ),
          ] else if (projects.isLoading)
            const SkeletonList(rows: 3, inline: true),
          for (final (id, title, options) in sections) ...[
            SectionHeader(
              key: Key('watch.add.$id'),
              title: title,
              padding: const EdgeInsets.only(
                top: TixSpace.s4,
                bottom: TixSpace.s1,
              ),
            ),
            for (final o in options)
              TixFilterOption(
                key: Key('watch.option.${o.id}'),
                label: o.label,
                note: o.note,
                leading: o.leading,
                selected: o.selected,
                onTap: o.onTap,
              ),
          ],
          if (sections.isEmpty && !projects.isLoading)
            Padding(
              padding: const EdgeInsets.all(TixSpace.s4),
              child: Text(
                l10n.activityAddNone,
                style: TextStyle(color: t.muted),
              ),
            ),
        ],
      ),
    );
  }
}

/// Replays Watch from a sequence number, or follows from now again.
class WatchReplaySheet extends ConsumerStatefulWidget {
  /// The sheet.
  const WatchReplaySheet({super.key});

  @override
  ConsumerState<WatchReplaySheet> createState() => _WatchReplaySheetState();
}

class _WatchReplaySheetState extends ConsumerState<WatchReplaySheet> {
  late final _since = TextEditingController(
    text: ref.read(watchFilterProvider).since?.toString() ?? '',
  );

  @override
  void dispose() {
    _since.dispose();
    super.dispose();
  }

  void _apply(int? since) {
    ref
        .read(watchFilterProvider.notifier)
        .change((q) => q.copyWith(since: () => since));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final on = ref.watch(watchFilterProvider.select((q) => q.since != null));
    return TixSheetBody(
      title: l10n.watchKeyReplay,
      actions: [
        if (on)
          TixButton.quiet(
            key: const Key('watch.replay.clear'),
            label: l10n.watchReplayNow,
            onPressed: () => _apply(null),
          )
        else
          TixButton.quiet(
            label: l10n.cancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        TixButton.primary(
          key: const Key('watch.apply'),
          label: l10n.auditApply,
          onPressed: () {
            final since = int.tryParse(_since.text.trim());
            _apply(since == null || since <= 0 ? null : since);
          },
        ),
      ],
      child: TixTextField(
        fieldKey: const Key('watch.since'),
        label: l10n.watchReplay,
        help: l10n.watchReplayHelp,
        controller: _since,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      ),
    );
  }
}

/// One event in the tail, as the web's activity feed draws a change: who
/// did it (avatar, name, handle), a coloured badge for what happened, the
/// project and subject, what the payload adds (states as status pills, a
/// comment's text), and its sequence number, when and through what.
class WatchRow extends StatelessWidget {
  /// Draws [event], naming [project] and [actor] when they are known.
  const WatchRow({
    required this.event,
    required this.onTap,
    required this.onDetails,
    this.project,
    this.actor,
    super.key,
  });

  /// The event.
  final TixEvent event;

  /// The event's project, when known.
  final Project? project;

  /// Who caused it, from the tenant's directory, when known.
  final Actor? actor;

  /// Opens what it is about, or its details. A long press copies its JSON.
  final VoidCallback onTap;

  /// Opens its details.
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tix;
    final at = event.occurredAt;
    final who = watchWho(l10n, event, actor);
    final channel = viaLabel(l10n, event.via);
    final muted = TextStyle(fontSize: TixText.xs, color: t.muted);
    final seq = event.seq;
    final json = wireJson(event);
    return ListTile(
      key: Key('watch.$seq'),
      onTap: onTap,
      onLongPress: json == null
          ? null
          : () => unawaited(copyJson(context, json)),
      leading: ActorLink(
        actor: event.actorId,
        child: ActorAvatar(
          key: Key('watch.$seq.avatar'),
          actorId: event.actorId,
          digest: actor?.avatarImage ?? '',
          label: who.name,
          seed: who.handle ?? who.name,
          icon: event.actorId.isEmpty ? Icons.settings_outlined : null,
        ),
      ),
      title: Wrap(
        spacing: TixSpace.s2,
        runSpacing: TixSpace.s1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ActorLink(
            key: Key('watch.$seq.actorLink'),
            actor: event.actorId,
            child: Text(
              who.name,
              key: Key('watch.$seq.actor'),
              style: TextStyle(
                fontSize: TixText.sm,
                fontWeight: FontWeight.w600,
                color: t.ink,
              ),
            ),
          ),
          if (who.handle case final handle?)
            Text(handle, key: Key('watch.$seq.handle'), style: muted),
          TixBadge(
            event.type,
            key: Key('watch.$seq.type'),
            tone: watchTone(event.type),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: TixSpace.s1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: TixSpace.s2,
              runSpacing: TixSpace.s1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (project case final p?) ProjectChip.of(p),
                Text(
                  watchSubject(event),
                  style: tixMono(context, size: TixText.sm, color: t.ink),
                ),
                ..._WatchWhat.of(context, event),
              ],
            ),
            _CommentPreview(event: event),
            const SizedBox(height: TixSpace.s1),
            Wrap(
              key: Key('watch.$seq.meta'),
              spacing: TixSpace.s2,
              runSpacing: TixSpace.s1,
              children: [
                Text(
                  '#${seq.toString().padLeft(6, '0')}',
                  style: tixMono(context, size: TixText.xs, color: t.muted),
                ),
                if (at != null) _Ago(at: at, style: muted),
                if (channel != null)
                  Text(channel, key: Key('watch.$seq.via'), style: muted),
              ],
            ),
          ],
        ),
      ),
      trailing: TixIconButton(
        key: Key('watch.details.$seq'),
        icon: Icons.data_object,
        tooltip: l10n.watchDetails,
        onPressed: onDetails,
      ),
    );
  }
}

/// What a row says happened beyond its subject: states as status pills,
/// else the one-line detail `tix watch` prints.
abstract final class _WatchWhat {
  static List<Widget> of(BuildContext context, TixEvent event) {
    final l10n = context.l10n;
    final p = event.payload;
    String text(String key) {
      final v = p[key];
      return v is String ? v.trim() : '';
    }

    final arrow = Text('→', style: TextStyle(color: context.tix.muted));
    switch (event.type) {
      case 'task.transitioned'
          when text('from').isNotEmpty && text('to').isNotEmpty:
        return [
          StatusPill(label: text('from')),
          arrow,
          StatusPill(label: text('to')),
        ];
      case 'task.created' when text('status').isNotEmpty:
        return [
          if (text('title').isNotEmpty) _detail(context, text('title')),
          StatusPill(label: text('status')),
        ];
      case 'task.released' when text('final_status').isNotEmpty:
        return [arrow, StatusPill(label: text('final_status'))];
      case 'comment.added' when p['edited'] == true:
        return [_detail(context, l10n.watchCommentEdited)];
    }
    final detail = watchDetail(l10n, event);
    return [if (detail.isNotEmpty) _detail(context, detail)];
  }

  static Widget _detail(BuildContext context, String text) => Text(
    text,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(fontSize: TixText.sm, color: context.tix.ink),
  );
}

/// A comment's first lines, fetched from its task since the event carries
/// no text, with its author when someone other than the actor wrote it.
class _CommentPreview extends ConsumerWidget {
  const _CommentPreview({required this.event});

  final TixEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final task = event.payload['ref'];
    if (event.type != 'comment.added' ||
        task is! String ||
        task.isEmpty ||
        event.subjectId.isEmpty) {
      return const SizedBox.shrink();
    }
    final comment = ref
        .watch(watchCommentProvider(task, event.subjectId))
        .value;
    final body = watchExcerpt(comment?.body ?? '');
    if (comment == null || body.isEmpty) return const SizedBox.shrink();
    final t = context.tix;
    final author = comment.authorActorId;
    final String text;
    if (author.isEmpty || author == event.actorId) {
      text = body;
    } else {
      final actors = ref.watch(watchActorsProvider).value ?? const {};
      text = context.l10n.watchCommentBy(actors[author]?.label ?? author, body);
    }
    return Container(
      key: Key('watch.${event.seq}.comment'),
      margin: const EdgeInsets.only(top: TixSpace.s1),
      padding: const EdgeInsetsDirectional.only(start: TixSpace.s2),
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: t.line, width: TixSpace.s1 / 2),
        ),
      ),
      child: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(fontSize: TixText.sm, color: t.ink),
      ),
    );
  }
}

/// How long ago [at] was, kept current while it shows, with the full time
/// on hover or long press.
class _Ago extends StatefulWidget {
  const _Ago({required this.at, required this.style});

  final DateTime at;
  final TextStyle style;

  @override
  State<_Ago> createState() => _AgoState();
}

class _AgoState extends State<_Ago> {
  late final Timer _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final times = context.times;
    return Tooltip(
      message: times.stamp(widget.at),
      child: Text(times.ago(widget.at), style: widget.style),
    );
  }
}

/// Opens everything [event] carries, with a way to what it is about.
Future<void> showWatchDetails(
  BuildContext context,
  TixEvent event,
  Map<String, Project> projects,
  Map<String, Actor> actors,
) {
  final route = watchRoute(event);
  return showTixSheet<void>(
    context,
    builder: (sheet) => TixSheetBody(
      title: event.type,
      actions: [
        if (wireJson(event) case final json?)
          CopyJsonButton(key: const Key('watch.detail.copyJson'), json: json),
        TixButton.quiet(
          label: context.l10n.close,
          onPressed: () => Navigator.of(sheet).pop(),
        ),
        if (route != null)
          TixButton.primary(
            key: const Key('watch.detail.open'),
            label: context.l10n.watchOpen,
            onPressed: () {
              Navigator.of(sheet).pop();
              unawaited(context.push(route));
            },
          ),
      ],
      child: WatchEventDetail(
        event: event,
        project: projects[event.projectId],
        actor: actors[event.actorId],
      ),
    ),
  );
}

/// Every field of one event and its full payload.
class WatchEventDetail extends StatelessWidget {
  /// Shows [event], naming [project] and [actor] when they are known.
  const WatchEventDetail({
    required this.event,
    this.project,
    this.actor,
    super.key,
  });

  /// The event.
  final TixEvent event;

  /// The event's project, when known.
  final Project? project;

  /// Who caused it, when the directory knows them.
  final Actor? actor;

  static const _pretty = JsonEncoder.withIndent('  ');

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final t = context.tix;
    final at = event.occurredAt;
    final via = event.via;
    final who = watchWho(l10n, event, actor);
    final facts = <(String, String)>[
      (l10n.watchSeq, '${event.seq}'),
      if (at != null) (l10n.auditWhen, context.times.stamp(at)),
      (
        l10n.auditActor,
        [
          who.name,
          ?who.handle,
          if (event.actorId.isNotEmpty && who.name != event.actorId)
            event.actorId,
        ].join(' '),
      ),
      (l10n.watchType, event.type),
      (
        l10n.auditSubject,
        '${watchSubject(event)}  ${event.subjectType} ${event.subjectId}',
      ),
      if (event.projectId.isNotEmpty)
        (
          l10n.watchProject,
          project == null
              ? event.projectId
              : '${project!.name} (${project!.key})  ${event.projectId}',
        ),
      if (viaLabel(l10n, via) case final channel?) (l10n.auditVia, channel),
      if (via != null && via.tokenName.isNotEmpty)
        (l10n.auditToken, via.tokenName),
      if (event.id.isNotEmpty) (l10n.watchEventId, event.id),
    ];
    return Column(
      key: Key('watch.detail.${event.seq}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (label, value) in facts)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: TixSpace.s1),
            child: Wrap(
              spacing: TixSpace.s2,
              children: [
                Text(label, style: theme.textTheme.bodySmall),
                SelectableText(value),
              ],
            ),
          ),
        const SizedBox(height: TixSpace.s3),
        Text(l10n.watchPayload, style: theme.textTheme.titleSmall),
        const SizedBox(height: TixSpace.s1),
        Container(
          padding: const EdgeInsets.all(TixSpace.s3),
          decoration: BoxDecoration(
            color: t.surface,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(TixRadius.md),
          ),
          child: SelectableText(
            _pretty.convert(event.payload),
            key: const Key('watch.payload'),
            style: tixMono(context, color: t.ink),
          ),
        ),
      ],
    );
  }
}
