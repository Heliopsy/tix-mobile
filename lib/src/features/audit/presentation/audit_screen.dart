// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/clock/clock.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/paging/paged.dart';
import 'package:tix_mobile/src/core/router/routes.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/core/theme/layout.dart';
import 'package:tix_mobile/src/core/time/times.dart';
import 'package:tix_mobile/src/core/widgets/actor_avatar.dart';
import 'package:tix_mobile/src/core/widgets/audit_entry_detail.dart';
import 'package:tix_mobile/src/core/widgets/copy_json.dart';
import 'package:tix_mobile/src/core/widgets/paged_list_view.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/wire.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_row.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_sheets.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_words.dart';
import 'package:tix_mobile/src/features/audit/presentation/legacy_audit_screen.dart';

/// Activity, the tenant's audit feed as tix's web shows it: one filter
/// expression drawn as pills, quick filters, Add filter and a time control,
/// then the entries newest first under day headings, runs folded. On a
/// server older than v0.78.0 the previous screen is drawn instead.
class AuditScreen extends ConsumerWidget {
  /// Opens Activity, narrowed to [filter] when given; [from] names the
  /// project the reader came from.
  const AuditScreen({this.filter, this.from = '', super.key});

  /// The activity filter expression to open with, from the address.
  final String? filter;

  /// The project key the reader came from, offered as a quick filter.
  final String from;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return switch (ref.watch(activityFilterSupportedProvider)) {
      AsyncData(value: true) => ActivityView(filter: filter, from: from),
      AsyncData() || AsyncError() => const LegacyAuditScreen(),
      _ => TixPage(
        title: context.l10n.activityTitle,
        body: const SkeletonList(),
      ),
    };
  }
}

/// The Activity feed on a server that answers the activity filter.
class ActivityView extends ConsumerStatefulWidget {
  /// The feed, opened on [filter] when given.
  const ActivityView({this.filter, this.from = '', super.key});

  /// The expression to open with.
  final String? filter;

  /// The project key the reader came from.
  final String from;

  @override
  ConsumerState<ActivityView> createState() => _ActivityViewState();
}

class _ActivityViewState extends ConsumerState<ActivityView> {
  final _field = FocusNode();
  final _scroll = ScrollController();
  int? _ceiling;
  int _top = 0;

  @override
  void initState() {
    super.initState();
    _apply(widget.filter);
    _scroll.addListener(_onScroll);
  }

  @override
  void didUpdateWidget(ActivityView old) {
    super.didUpdateWidget(old);
    if (widget.filter != old.filter) _apply(widget.filter);
  }

  void _apply(String? filter) {
    if (filter == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(activityExpressionProvider.notifier).set(filter);
    });
  }

  @override
  void dispose() {
    _field.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final away = _scroll.hasClients && _scroll.offset > TixSpace.s5;
    if (away && _ceiling == null) {
      _ceiling = _top;
    } else if (!away && _ceiling != null) {
      setState(() => _ceiling = null);
    }
  }

  void _showNew() {
    setState(() => _ceiling = null);
    if (_scroll.hasClients) {
      _scroll.animateTo(
        0,
        duration: TixMotion.of(context, TixMotion.base),
        curve: TixMotion.ease,
      );
    }
  }

  void _addTerm(ActivityTerm term) {
    ref.read(auditSelectionProvider.notifier).clear();
    ref
        .read(activityExpressionProvider.notifier)
        .edit((e) => ActivityExpr.add(e, term));
  }

  void _openEntry(AuditEntry entry) {
    if (context.isTwoPane) {
      ref.read(auditSelectionProvider.notifier).show(entry);
      return;
    }
    unawaited(
      showTixSheet<void>(
        context,
        builder: (context) => TixSheetBody(
          title: _entryTitle(entry),
          actions: [
            if (wireJson(entry) case final json?)
              CopyJsonButton(key: const Key('audit.copyJson'), json: json),
            TixButton.quiet(
              label: context.l10n.close,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
          child: AuditEntryDetail(entry: entry),
        ),
      ),
    );
  }

  void _openTask(String projectKey, String ref) =>
      context.go(Routes.task(projectKey, ref));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final expr = ref.watch(activityExpressionProvider);
    final feed = activityFeedProvider(expr);
    final value = ref.watch(feed);
    final picked = ref.watch(auditSelectionProvider);
    final vocab = ActivityVocab(
      facets: ref.watch(activityFacetsProvider).value,
      projects: ref.watch(activityProjectsProvider).value ?? const [],
      me: ref.watch(currentAccessProvider).value?.actor,
      localFacets: ref.watch(activityRunsSupportedProvider).value ?? false,
    );
    final twoPane = context.isTwoPane;
    final refused = switch (value.error) {
      TixException(kind: TixErrorKind.invalid || TixErrorKind.notFound) =>
        expr.isNotEmpty,
      _ => false,
    };
    final actions = ActivityRowActions(
      addTerm: _addTerm,
      openEntry: _openEntry,
      openTask: _openTask,
    );
    final bar = _FilterBar(
      focus: _field,
      from: widget.from,
      vocab: vocab,
      error: refused ? value.error! as TixException : null,
    );
    final body = switch (value) {
      AsyncValue(hasValue: true, value: final paged?) when !refused => _Feed(
        paged: paged,
        expr: expr,
        vocab: vocab,
        actions: actions,
        selectedSeq: twoPane ? picked : null,
        controller: _scroll,
        ceiling: _ceiling,
        onTop: (top) => _top = top,
        onShowNew: _showNew,
        onRefresh: () => ref.refresh(feed.future),
        onLoadMore: () => ref.read(feed.notifier).loadMore(),
      ),
      AsyncError() when refused => EmptyState(
        icon: Icons.filter_alt_off_outlined,
        title: l10n.activityRefused,
        body: l10n.activityRefusedBody,
        action: TixAction(
          key: const Key('audit.clear'),
          label: l10n.auditClear,
          onPressed: () =>
              ref.read(activityExpressionProvider.notifier).set(''),
        ),
      ),
      AsyncError(:final error) => ErrorState(
        error: error,
        onRetry: () => ref.invalidate(feed),
      ),
      _ => const SkeletonList(),
    };
    final list = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        bar,
        Expanded(child: body),
      ],
    );
    return CommandScope(
      commands: [
        TixCommand(
          id: 'activity.filter',
          label: l10n.filterFocus,
          group: l10n.activityTitle,
          icon: Icons.search,
          action: KeyActions.listFilter,
          run: _field.requestFocus,
        ),
        TixCommand(
          id: 'activity.addFilter',
          label: l10n.activityAddFilter,
          group: l10n.activityTitle,
          icon: Icons.add,
          run: () => unawaited(
            showTixSheet<void>(
              context,
              builder: (_) => const ActivityAddFilter(),
            ),
          ),
        ),
      ],
      child: TixPage(
        title: l10n.activityTitle,
        subtitle: l10n.auditSubtitle,
        body: !twoPane
            ? list
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: list),
                  VerticalDivider(width: 1, color: context.tix.line),
                  Expanded(
                    flex: 2,
                    child: _DetailPane(
                      entry: value.value?.items
                          .where((e) => e.seq == picked)
                          .firstOrNull,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

String _entryTitle(AuditEntry entry) {
  final summary = entry.display?.summary ?? '';
  return summary.isEmpty ? entry.action : summary;
}

/// The entry picked on a wide window, beside the feed.
class _DetailPane extends StatelessWidget {
  const _DetailPane({required this.entry});

  final AuditEntry? entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entry = this.entry;
    if (entry == null) {
      return EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.auditPick,
        body: l10n.auditPickBody,
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TixSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _entryTitle(entry),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: TixSpace.s1),
          Text(
            entry.action,
            style: tixMono(context, size: TixText.xs, color: context.tix.muted),
          ),
          if (wireJson(entry) case final json?) ...[
            const SizedBox(height: TixSpace.s2),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: CopyJsonButton(
                key: const Key('audit.copyJson'),
                json: json,
                size: TixButtonSize.small,
              ),
            ),
          ],
          const SizedBox(height: TixSpace.s3),
          AuditEntryDetail(entry: entry),
        ],
      ),
    );
  }
}

/// The feed: day headings and rows, a page at a time, with rows a live
/// refresh put above the reader held behind a pill while they read below.
class _Feed extends ConsumerWidget {
  const _Feed({
    required this.paged,
    required this.expr,
    required this.vocab,
    required this.actions,
    required this.selectedSeq,
    required this.controller,
    required this.ceiling,
    required this.onTop,
    required this.onShowNew,
    required this.onRefresh,
    required this.onLoadMore,
  });

  final Paged<AuditEntry> paged;
  final String expr;
  final ActivityVocab vocab;
  final ActivityRowActions actions;
  final int? selectedSeq;
  final ScrollController controller;
  final int? ceiling;
  final ValueChanged<int> onTop;
  final VoidCallback onShowNew;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.times.style;
    final now = ref.watch(clockProvider)();
    final today = style.day(now);
    final cut = ceiling;
    final shown = cut == null
        ? paged.items
        : paged.items.where((e) => e.seq <= cut).toList();
    final waiting = paged.items.length - shown.length;
    if (paged.items.isNotEmpty) onTop(paged.items.first.seq);
    final lines = foldFeed(shown, style.day);
    final narrowest = ActivityExpr.narrowest(expr);
    final empty = expr.isEmpty
        ? EmptyState(
            icon: Icons.manage_search,
            title: l10n.auditEmpty,
            body: l10n.auditEmptyBody,
          )
        : EmptyState(
            icon: Icons.manage_search,
            title: l10n.auditNoMatch,
            body: l10n.activityNoMatchBody,
            action: narrowest == null
                ? null
                : TixAction(
                    key: const Key('activity.widen'),
                    label: l10n.activityDrop(narrowest.raw),
                    icon: Icons.close,
                    onPressed: () => ref
                        .read(activityExpressionProvider.notifier)
                        .edit((e) => ActivityExpr.remove(e, narrowest)),
                  ),
          );
    return Stack(
      children: [
        PagedListView<FeedLine>(
          controller: controller,
          paged: Paged(
            items: lines,
            cursor: paged.cursor,
            loadingMore: paged.loadingMore,
            moreError: paged.moreError,
          ),
          empty: empty,
          onRefresh: onRefresh,
          onLoadMore: onLoadMore,
          padding: const EdgeInsets.only(bottom: TixSpace.s6),
          itemBuilder: (context, line) => switch (line) {
            FeedDay(:final day) => TixDayHeading(
              today.difference(day).inDays == 0
                  ? l10n.inboxToday
                  : today.difference(day).inDays == 1
                  ? l10n.inboxYesterday
                  : style.longDate(day),
            ),
            final FeedRun run => ActivityRow(
              key: ValueKey('run.${run.latest.seq}'),
              run: run,
              vocab: vocab,
              actions: actions,
              selectedSeq: selectedSeq,
            ),
          },
        ),
        if (waiting > 0)
          Positioned(
            top: TixSpace.s1,
            left: 0,
            right: 0,
            child: Center(
              child: NewRowsPill(
                key: const Key('activity.newAbove'),
                count: waiting,
                onPressed: onShowNew,
              ),
            ),
          ),
      ],
    );
  }
}

/// The filter bar: the expression, its terms as pills, Add filter, the
/// time control and the quick filters.
class _FilterBar extends ConsumerStatefulWidget {
  const _FilterBar({
    required this.focus,
    required this.from,
    required this.vocab,
    required this.error,
  });

  final FocusNode focus;
  final String from;
  final ActivityVocab vocab;
  final TixException? error;

  @override
  ConsumerState<_FilterBar> createState() => _FilterBarState();
}

class _FilterBarState extends ConsumerState<_FilterBar> {
  late final _text = TextEditingController(
    text: ref.read(activityExpressionProvider),
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(String Function(String) edit) {
    ref.read(auditSelectionProvider.notifier).clear();
    ref.read(activityExpressionProvider.notifier).edit(edit);
  }

  Future<void> _addFilter() =>
      showTixSheet<void>(context, builder: (_) => const ActivityAddFilter());

  Future<void> _time() =>
      showTixSheet<void>(context, builder: (_) => const ActivityTimeSheet());

  Widget? _leading(ActivityTerm term) {
    final vocab = widget.vocab;
    switch (term.key) {
      case 'actor':
        final a = vocab.actor(term.value);
        if (a == null) return null;
        return ActorAvatar(
          actorId: a.id,
          label: a.name,
          digest: avatarDigest(a.avatarUrl),
          size: 18,
        );
      case 'project':
        final p = vocab.project(term.value);
        if (p == null) return null;
        return ProjectMark.of(p, size: 18);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = context.times.style;
    final now = ref.watch(clockProvider)();
    final expr = ref.watch(activityExpressionProvider);
    ref.listen(activityExpressionProvider, (_, next) {
      if (_text.text != next) _text.text = next;
    });
    final terms = ActivityExpr.terms(expr);
    final error = widget.error;
    final bad = error == null
        ? null
        : ref.watch(activityBadTermProvider(expr)).value;
    final today = ActivityTerm.of(
      'since',
      ActivityExpr.instant(activityToday(style, now)),
    );
    final week = ActivityTerm.of(
      'since',
      ActivityExpr.instant(activityWeekStart(style, now)),
    );
    final mine = ActivityTerm.of('actor', 'me');
    final from = widget.from;
    final fromTerm = from.isEmpty ? null : ActivityTerm.of('project', from);
    final fromName = from.isEmpty
        ? ''
        : widget.vocab.project(from)?.name ?? from;
    final windowOn =
        ActivityExpr.since(expr) != null || ActivityExpr.until(expr) != null;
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
          TixSearchField(
            fieldKey: const Key('audit.text'),
            controller: _text,
            focusNode: widget.focus,
            hint: l10n.activityFilterHint,
            onChanged: (_) {},
            onSubmitted: (v) => _set((_) => v),
          ),
          if (error != null) ...[
            const SizedBox(height: TixSpace.s1),
            Text(
              error.message.isEmpty ? l10n.activityRefused : error.message,
              key: const Key('filter.error'),
              style: TextStyle(color: context.tix.danger, fontSize: TixText.xs),
            ),
          ],
          if (terms.isNotEmpty) ...[
            const SizedBox(height: TixSpace.s2),
            Semantics(
              container: true,
              label: l10n.auditActive,
              child: Wrap(
                spacing: TixSpace.s1,
                runSpacing: TixSpace.s1,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final (i, term) in terms.indexed)
                    TixTermPill(
                      key: Key('activity.pill.$i'),
                      name: activityTermName(l10n, term),
                      value: activityTermValue(
                        l10n,
                        style,
                        widget.vocab,
                        term,
                        now: now,
                      ),
                      negated: term.negated,
                      bad: bad == i,
                      leading: _leading(term),
                      flipLabel: term.isTime
                          ? l10n.activityTime
                          : term.negated
                          ? l10n.activityInclude
                          : l10n.activityExcludeTerm,
                      onFlip: term.isTime
                          ? () => unawaited(_time())
                          : () => _set((e) => ActivityExpr.flip(e, i)),
                      removeLabel: l10n.filterRemoveTerm(term.raw),
                      onRemove: () => _set((e) => ActivityExpr.remove(e, term)),
                    ),
                  TixButton.quiet(
                    key: const Key('audit.clear'),
                    label: l10n.activityClearAll,
                    size: TixButtonSize.small,
                    onPressed: () => _set((_) => ''),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: TixSpace.s2),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                TixButton(
                  key: const Key('activity.add'),
                  label: l10n.activityAddFilter,
                  icon: Icons.add,
                  size: TixButtonSize.small,
                  onPressed: () => unawaited(_addFilter()),
                ),
                const SizedBox(width: TixSpace.s2),
                TixButton(
                  key: const Key('activity.time'),
                  label: activityWindowLabel(l10n, style, expr, now: now),
                  icon: Icons.schedule,
                  intent: windowOn
                      ? TixButtonIntent.primary
                      : TixButtonIntent.secondary,
                  size: TixButtonSize.small,
                  onPressed: () => unawaited(_time()),
                ),
                const SizedBox(width: TixSpace.s3),
                TixFilterChip(
                  key: const Key('activity.preset.mine'),
                  label: l10n.activityMine,
                  icon: Icons.person_outline,
                  selected: terms.contains(mine),
                  onSelected: (_) => _set((e) => ActivityExpr.toggle(e, mine)),
                ),
                const SizedBox(width: TixSpace.s2),
                TixFilterChip(
                  key: const Key('activity.preset.people'),
                  label: l10n.activityPeopleOnly,
                  icon: Icons.group_outlined,
                  selected: ActivityExpr.hasPeopleOnly(expr),
                  onSelected: (_) => _set(ActivityExpr.togglePeopleOnly),
                ),
                const SizedBox(width: TixSpace.s2),
                for (final (key, label, term) in [
                  ('today', l10n.inboxToday, today),
                  ('week', l10n.activityThisWeek, week),
                ]) ...[
                  TixFilterChip(
                    key: Key('activity.preset.$key'),
                    label: label,
                    icon: Icons.calendar_today_outlined,
                    selected: terms.contains(term),
                    onSelected: (on) => _set(
                      (e) => on
                          ? ActivityExpr.window(e, since: term.value)
                          : ActivityExpr.remove(e, term),
                    ),
                  ),
                  const SizedBox(width: TixSpace.s2),
                ],
                if (fromTerm != null)
                  TixFilterChip(
                    key: const Key('activity.preset.project'),
                    label: l10n.activityProjectPreset(fromName),
                    icon: Icons.folder_outlined,
                    selected: terms.contains(fromTerm),
                    onSelected: (_) =>
                        _set((e) => ActivityExpr.toggle(e, fromTerm)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
