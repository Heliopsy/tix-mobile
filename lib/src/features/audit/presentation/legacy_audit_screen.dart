// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/l10n/via_label.dart';
import 'package:tix_mobile/src/core/theme/layout.dart';
import 'package:tix_mobile/src/core/time/times.dart';
import 'package:tix_mobile/src/core/widgets/async_body.dart';
import 'package:tix_mobile/src/core/widgets/audit_entry_detail.dart';
import 'package:tix_mobile/src/core/widgets/copy_json.dart';
import 'package:tix_mobile/src/core/widgets/paged_list_view.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/data/models/wire.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';
import 'package:tix_mobile/src/features/audit/presentation/audit_labels.dart';

/// Activity as it was before tix answered the activity filter: every
/// change, newest first, narrowed by text, kind of record, surface,
/// channel, actor, action, token and day, with each entry's detail beside
/// the list on a wide window. Drawn for a server older than v0.78.0.
class LegacyAuditScreen extends ConsumerWidget {
  /// Creates the screen.
  const LegacyAuditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final query = ref.watch(auditFilterProvider);
    final log = auditLogProvider(query);
    final picked = ref.watch(auditSelectionProvider);
    final twoPane = context.isTwoPane;
    final list = AsyncBody(
      value: ref.watch(log),
      onRetry: () => ref.invalidate(log),
      data: (paged) => PagedListView(
        paged: paged,
        header: const _Filters(),
        empty: EmptyState(
          icon: Icons.manage_search,
          title: query.isEmpty ? l10n.auditEmpty : l10n.auditNoMatch,
          body: query.isEmpty ? l10n.auditEmptyBody : l10n.auditNoMatchBody,
        ),
        onRefresh: () => ref.refresh(log.future),
        onLoadMore: () => ref.read(log.notifier).loadMore(),
        itemBuilder: (context, entry) => AuditRow(
          entry: entry,
          selected: twoPane && entry.seq == picked,
          onTap: () {
            if (twoPane) {
              ref.read(auditSelectionProvider.notifier).show(entry);
            } else {
              unawaited(
                showTixSheet<void>(
                  context,
                  builder: (context) => TixSheetBody(
                    title: entry.action,
                    actions: [
                      if (wireJson(entry) case final json?)
                        CopyJsonButton(
                          key: const Key('audit.copyJson'),
                          json: json,
                        ),
                      TixButton.quiet(
                        label: l10n.close,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                    child: AuditEntryDetail(entry: entry),
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
    return TixPage(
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
                  child: () {
                    final entry = ref
                        .watch(log)
                        .value
                        ?.items
                        .where((e) => e.seq == picked)
                        .firstOrNull;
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
                            entry.action,
                            style: Theme.of(context).textTheme.titleLarge,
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
                  }(),
                ),
              ],
            ),
    );
  }
}

class _Filters extends ConsumerStatefulWidget {
  const _Filters();

  @override
  ConsumerState<_Filters> createState() => _FiltersState();
}

class _FiltersState extends ConsumerState<_Filters> {
  late final _text = TextEditingController(
    text: ref.read(auditFilterProvider).text,
  );

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _set(AuditQuery query) {
    ref.read(auditSelectionProvider.notifier).clear();
    ref.read(auditFilterProvider.notifier).change((_) => query);
  }

  Future<void> _more(AuditQuery query) async {
    final next = await showTixSheet<AuditQuery>(
      context,
      builder: (_) => AuditFilterForm(query: query),
    );
    if (next != null) _set(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final q = ref.watch(auditFilterProvider);
    final actors = ref.watch(auditActorsProvider).value;
    String day(DateTime d) => context.times.style.calendar(d);
    Widget term(String id, String name, String value, AuditQuery without) {
      final label = l10n.auditTerm(name, value);
      return TixTermChip(
        key: Key('audit.active.$id'),
        term: label,
        removeLabel: l10n.filterRemoveTerm(label),
        onRemove: () => _set(without),
      );
    }

    final terms = [
      if (q.text.isNotEmpty)
        TixTermChip(
          key: const Key('audit.active.text'),
          term: l10n.auditTerm(l10n.auditText, q.text),
          removeLabel: l10n.filterRemoveTerm(q.text),
          onRemove: () {
            _text.clear();
            _set(q.copyWith(text: ''));
          },
        ),
      if (q.subjectType.isNotEmpty)
        term(
          'kind',
          l10n.auditKind,
          auditKindLabel(l10n, q.subjectType),
          q.copyWith(subjectType: ''),
        ),
      for (final v in q.vias)
        term(
          'via.$v',
          l10n.auditVia,
          viaKindLabel(l10n, v),
          q.copyWith(vias: {...q.vias}..remove(v)),
        ),
      for (final s in q.sources)
        term(
          'source.${s.value}',
          l10n.auditSource,
          auditSourceLabel(l10n, s),
          q.copyWith(sources: {...q.sources}..remove(s)),
        ),
      if (q.actorId.isNotEmpty)
        term(
          'actor',
          l10n.auditActor,
          actors?[q.actorId]?.label ?? q.actorId,
          q.copyWith(actorId: ''),
        ),
      if (q.action.isNotEmpty)
        term('action', l10n.auditAction, q.action, q.copyWith(action: '')),
      if (q.token.isNotEmpty)
        term('token', l10n.auditToken, q.token, q.copyWith(token: '')),
      if (q.since case final d?)
        TixTermChip(
          key: const Key('audit.active.since'),
          term: l10n.auditSince(day(d)),
          removeLabel: l10n.filterRemoveTerm(l10n.auditSince(day(d))),
          onRemove: () => _set(q.copyWith(since: () => null)),
        ),
      if (q.until case final d?)
        TixTermChip(
          key: const Key('audit.active.until'),
          term: l10n.auditUntil(day(d)),
          removeLabel: l10n.filterRemoveTerm(l10n.auditUntil(day(d))),
          onRemove: () => _set(q.copyWith(until: () => null)),
        ),
    ];
    final inSheet =
        [
          q.actorId,
          q.action,
          q.token,
          q.subjectType,
        ].where((s) => s.isNotEmpty).length +
        q.sources.length +
        (q.since == null ? 0 : 1) +
        (q.until == null ? 0 : 1);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        TixSpace.s4,
        TixSpace.s3,
        TixSpace.s4,
        TixSpace.s2,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TixSearchField(
            fieldKey: const Key('audit.text'),
            controller: _text,
            hint: l10n.auditSearch,
            onChanged: (_) {},
            onSubmitted: (v) => _set(q.copyWith(text: v.trim())),
          ),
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
                  ...terms,
                  TixButton.quiet(
                    key: const Key('audit.clear'),
                    label: l10n.auditClear,
                    size: TixButtonSize.small,
                    onPressed: () {
                      _text.clear();
                      _set(const AuditQuery());
                    },
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: TixSpace.s2),
          Semantics(
            container: true,
            label: l10n.auditVia,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  TixButton(
                    key: const Key('audit.more'),
                    label: inSheet == 0
                        ? l10n.auditMoreFilters
                        : l10n.auditMoreFiltersCount(inSheet),
                    icon: Icons.tune,
                    size: TixButtonSize.small,
                    onPressed: () => _more(q),
                  ),
                  const SizedBox(width: TixSpace.s2),
                  for (final v in AuditQuery.viaKinds) ...[
                    TixFilterChip(
                      key: Key('audit.via.$v'),
                      label: viaKindLabel(l10n, v),
                      selected: q.vias.contains(v),
                      onSelected: (on) => _set(
                        q.copyWith(
                          vias: on ? {...q.vias, v} : ({...q.vias}..remove(v)),
                        ),
                      ),
                    ),
                    const SizedBox(width: TixSpace.s2),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Narrows the audit log by kind of record, surface, actor, action, API
/// token and calendar days.
class AuditFilterForm extends ConsumerStatefulWidget {
  /// A form starting from [query].
  const AuditFilterForm({required this.query, super.key});

  /// The current query.
  final AuditQuery query;

  @override
  ConsumerState<AuditFilterForm> createState() => _AuditFilterFormState();
}

class _AuditFilterFormState extends ConsumerState<AuditFilterForm> {
  late final _actor = TextEditingController(text: widget.query.actorId);
  late final _action = TextEditingController(text: widget.query.action);
  late final _token = TextEditingController(text: widget.query.token);
  late Set<Source> _sources = {...widget.query.sources};
  late String _kind = widget.query.subjectType;
  late DateTime? _since = widget.query.since;
  late DateTime? _until = widget.query.until;

  @override
  void dispose() {
    _actor.dispose();
    _action.dispose();
    _token.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime? initial, DateTime first, DateTime last) {
    final want = initial ?? last;
    return showDatePicker(
      context: context,
      initialDate: want.isBefore(first)
          ? first
          : want.isAfter(last)
          ? last
          : want,
      firstDate: first,
      lastDate: last,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodySmall;
    final today = DateUtils.dateOnly(DateTime.now());
    final earliest = DateTime(2000);
    String day(DateTime? d) =>
        d == null ? l10n.auditAnyTime : context.times.style.calendar(d);
    const gap = SizedBox(height: TixSpace.s3);
    final actors = ref.watch(auditActorsProvider).value;
    return TixSheetBody(
      title: l10n.auditFilters,
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('audit.apply'),
          label: l10n.auditApply,
          onPressed: () => Navigator.of(context).pop(
            widget.query.copyWith(
              actorId: _actor.text.trim(),
              action: _action.text.trim(),
              token: _token.text.trim(),
              sources: _sources,
              subjectType: _kind,
              since: () => _since,
              until: () => _until,
            ),
          ),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.auditKind, style: small),
          Text(
            l10n.auditKindHelp,
            style: small?.copyWith(color: context.tix.muted),
          ),
          const SizedBox(height: TixSpace.s1),
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            children: [
              for (final k in AuditQuery.subjectKinds)
                TixFilterChip(
                  key: Key('audit.kind.$k'),
                  label: auditKindLabel(l10n, k),
                  selected: _kind == k,
                  onSelected: (on) => setState(() => _kind = on ? k : ''),
                ),
            ],
          ),
          gap,
          Text(l10n.auditSource, style: small),
          const SizedBox(height: TixSpace.s1),
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            children: [
              for (final s in Source.values)
                TixFilterChip(
                  key: Key('audit.source.${s.value}'),
                  label: auditSourceLabel(l10n, s),
                  selected: _sources.contains(s),
                  onSelected: (on) => setState(
                    () => _sources = on
                        ? {..._sources, s}
                        : ({..._sources}..remove(s)),
                  ),
                ),
            ],
          ),
          gap,
          if (actors == null)
            TixTextField(
              fieldKey: const Key('audit.actor'),
              label: l10n.auditActor,
              help: l10n.auditActorHelp,
              controller: _actor,
            )
          else
            TixSelectField<String>(
              fieldKey: const Key('audit.actor'),
              label: l10n.auditActor,
              value: _actor.text.trim(),
              width: double.infinity,
              options: [
                TixOption('', l10n.auditAnyone),
                for (final a
                    in actors.values.toList()..sort(
                      (a, b) => a.label.toLowerCase().compareTo(
                        b.label.toLowerCase(),
                      ),
                    ))
                  TixOption(
                    a.id,
                    a.displayName.isNotEmpty && a.handle.isNotEmpty
                        ? '${a.displayName} (@${a.handle})'
                        : a.label,
                  ),
              ],
              onChanged: (v) => setState(() => _actor.text = v ?? ''),
            ),
          gap,
          TixTextField(
            fieldKey: const Key('audit.action'),
            label: l10n.auditAction,
            hint: 'task.create',
            controller: _action,
          ),
          gap,
          TixTextField(
            fieldKey: const Key('audit.token'),
            label: l10n.auditToken,
            help: l10n.auditTokenHelp,
            controller: _token,
          ),
          gap,
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              TixButton(
                key: const Key('audit.since'),
                label: l10n.auditSince(day(_since)),
                icon: Icons.event,
                size: TixButtonSize.small,
                onPressed: () async {
                  final d = await _pick(_since, earliest, _until ?? today);
                  if (d != null) setState(() => _since = d);
                },
              ),
              TixButton(
                key: const Key('audit.until'),
                label: l10n.auditUntil(day(_until)),
                icon: Icons.event,
                size: TixButtonSize.small,
                onPressed: () async {
                  final d = await _pick(_until, _since ?? earliest, today);
                  if (d != null) setState(() => _until = d);
                },
              ),
              if (_since != null || _until != null)
                TixButton.quiet(
                  label: l10n.auditAnyTime,
                  size: TixButtonSize.small,
                  onPressed: () => setState(() {
                    _since = null;
                    _until = null;
                  }),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One audit entry in the list: what happened in words, who did it, to
/// which record, how long ago and through which channel.
class AuditRow extends ConsumerWidget {
  /// Draws [entry].
  const AuditRow({
    required this.entry,
    required this.onTap,
    this.selected = false,
    super.key,
  });

  /// The entry.
  final AuditEntry entry;

  /// Opens its detail. A long press copies its JSON.
  final VoidCallback onTap;

  /// Whether its detail is shown beside the list.
  final bool selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = entry.occurredAt;
    final json = wireJson(entry);
    final actors = ref.watch(auditActorsProvider).value;
    final phrase = auditActionLabel(l10n, entry.action);
    final who = entry.actorId.isEmpty
        ? l10n.auditSystem
        : actors?[entry.actorId]?.label ?? auditShortId(entry.actorId);
    final record = auditRecordLabel(entry);
    return ListTile(
      key: Key('audit.${entry.seq}'),
      selected: selected,
      title: phrase == null
          ? Text(
              entry.action,
              style: tixMono(context, size: TixText.sm, color: context.tix.ink),
            )
          : Text(phrase),
      subtitle: Text(
        [
          who,
          if (entry.subjectType.isEmpty)
            record
          else
            '${auditKindLabel(l10n, entry.subjectType)} $record',
          if (at != null) context.times.ago(at),
          ?viaLabel(l10n, entry.via),
        ].join(' · '),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
      onLongPress: json == null
          ? null
          : () => unawaited(copyJson(context, json)),
    );
  }
}
