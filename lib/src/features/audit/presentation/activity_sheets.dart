// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/session/access.dart';
import 'package:tix_mobile/src/core/time/times.dart';
import 'package:tix_mobile/src/core/widgets/actor_avatar.dart';
import 'package:tix_mobile/src/data/models/integrations.dart';
import 'package:tix_mobile/src/features/audit/application/audit.dart';
import 'package:tix_mobile/src/features/audit/presentation/activity_words.dart';

/// One option of Add filter: the term it adds and how it reads.
class _Option {
  const _Option({
    required this.term,
    required this.label,
    this.note = '',
    this.leading,
  });

  final ActivityTerm term;
  final String label;
  final String note;
  final Widget? leading;

  bool matches(String q) =>
      q.isEmpty ||
      label.toLowerCase().contains(q) ||
      note.toLowerCase().contains(q);
}

/// A section of Add filter, in groups that may carry a heading.
class _Section {
  const _Section(this.id, this.title, this.groups);

  final String id;
  final String title;
  final List<(String, List<_Option>)> groups;
}

/// Add filter: everything Activity can be narrowed by, in sections, with a
/// search over all of them. Choosing an option adds its term, or takes it
/// out when it is in force; the slashed circle excludes it instead.
class ActivityAddFilter extends ConsumerStatefulWidget {
  /// The sheet.
  const ActivityAddFilter({super.key});

  @override
  ConsumerState<ActivityAddFilter> createState() => _ActivityAddFilterState();
}

class _ActivityAddFilterState extends ConsumerState<ActivityAddFilter> {
  var _query = '';

  List<_Section> _sections(AppLocalizations l10n, ActivityVocab vocab) {
    final facets = vocab.facets;
    final me = vocab.me;
    final people = <_Option>[
      _Option(
        term: ActivityTerm.of('actor', 'me'),
        label: l10n.activityMe,
        note: me == null || me.handle.isEmpty ? '' : '@${me.handle}',
        leading: me == null
            ? const Icon(Icons.person_outline, size: 18)
            : ActorAvatar(
                actorId: me.id,
                label: me.handle.isEmpty ? me.id : me.handle,
                digest: me.avatarImage,
                size: 22,
              ),
      ),
      for (final a in facets?.actors ?? const <AuditActor>[])
        if (me == null || a.id != me.id)
          _Option(
            term: ActivityTerm.of(
              'actor',
              a.handle.isNotEmpty ? '@${a.handle}' : a.id,
            ),
            label: a.name,
            note: a.handle.isNotEmpty && a.handle != a.name
                ? '@${a.handle}'
                : '',
            leading: ActorAvatar(
              actorId: a.id,
              label: a.name,
              digest: avatarDigest(a.avatarUrl),
              size: 22,
            ),
          ),
    ];
    final projects = [
      for (final p in vocab.projects)
        _Option(
          term: ActivityTerm.of('project', p.key),
          label: p.name.isEmpty ? p.key : p.name,
          note: p.key,
          leading: ProjectMark.of(p, size: 22),
        ),
    ];
    final kinds = [
      for (final k in facets?.kinds ?? const <AuditKind>[])
        _Option(
          term: ActivityTerm.of('kind', k.type),
          label: vocab.kind(l10n, k.type),
          note: k.type,
        ),
    ];
    final kindGroups = [
      for (final (i, title) in [
        l10n.activityKindsWork,
        l10n.activityKindsPeople,
        l10n.activityKindsSettings,
      ].indexed)
        (
          title,
          [
            for (final o in kinds)
              if (i < activityKindGroups.length
                  ? activityKindGroups[i].contains(o.term.value)
                  : !activityKindGroups.any((g) => g.contains(o.term.value)))
                o,
          ],
        ),
    ];
    final actionGroups = <String, List<_Option>>{};
    for (final a in facets?.actions ?? const <AuditAction>[]) {
      final kind = a.kinds.isEmpty ? '' : a.kinds.first;
      actionGroups
          .putIfAbsent(kind, () => [])
          .add(
            _Option(
              term: ActivityTerm.of('action', a.value),
              label: a.label.isEmpty ? a.value : a.label,
              note: a.value,
            ),
          );
    }
    final channels = [
      for (final c in facets?.vias ?? const <AuditChoice>[])
        _Option(
          term: ActivityTerm.of('via', c.value),
          label: vocab.via(l10n, c.value),
          note: c.value,
        ),
    ];
    final tokens = [
      for (final name in facets?.tokens ?? const <String>[])
        _Option(
          term: ActivityTerm.of('token', name),
          label: name,
          leading: const Icon(Icons.key_outlined, size: 18),
        ),
    ];
    return [
      _Section('person', l10n.activityKeyPerson, [('', people)]),
      _Section('project', l10n.activityKeyProject, [('', projects)]),
      _Section('kind', l10n.activityKeyKind, kindGroups),
      _Section('action', l10n.activityKeyAction, [
        for (final MapEntry(:key, :value) in actionGroups.entries)
          (key.isEmpty ? '' : vocab.kind(l10n, key), value),
      ]),
      _Section('channel', l10n.activityKeyChannel, [('', channels)]),
      _Section('token', l10n.activityKeyToken, [('', tokens)]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.tix;
    final expr = ref.watch(activityExpressionProvider);
    final facets = ref.watch(activityFacetsProvider);
    final vocab = ActivityVocab(
      facets: facets.value,
      projects: ref.watch(activityProjectsProvider).value ?? const [],
      me: ref.watch(currentAccessProvider).value?.actor,
      localFacets: ref.watch(activityRunsSupportedProvider).value ?? false,
    );
    final notifier = ref.read(activityExpressionProvider.notifier);
    final q = _query.trim().toLowerCase();
    final terms = ActivityExpr.terms(expr);
    final sections = [
      for (final s in _sections(l10n, vocab))
        _Section(s.id, s.title, [
          for (final (title, options) in s.groups)
            if (options.where((o) => o.matches(q)).toList() case final kept
                when kept.isNotEmpty)
              (title, kept),
        ]),
    ].where((s) => s.groups.isNotEmpty);
    return TixSheetBody(
      title: l10n.activityAddFilter,
      actions: [
        TixButton.primary(
          key: const Key('activity.add.done'),
          label: l10n.activityDone,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TixSearchField(
            fieldKey: const Key('activity.add.search'),
            hint: l10n.activityAddSearch,
            onChanged: (v) => setState(() => _query = v),
          ),
          if (facets.hasError) ...[
            const SizedBox(height: TixSpace.s2),
            ErrorState(
              error: facets.error!,
              compact: true,
              onRetry: () => ref.invalidate(activityFacetsProvider),
            ),
          ] else if (facets.isLoading)
            const SkeletonList(rows: 4, inline: true),
          for (final s in sections) ...[
            SectionHeader(
              key: Key('activity.add.${s.id}'),
              title: s.title,
              padding: const EdgeInsets.only(
                top: TixSpace.s4,
                bottom: TixSpace.s1,
              ),
            ),
            for (final (title, options) in s.groups) ...[
              if (title.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(
                    top: TixSpace.s2,
                    bottom: TixSpace.s1,
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: TixText.xs,
                      fontWeight: FontWeight.w600,
                      color: t.muted,
                    ),
                  ),
                ),
              for (final o in options)
                TixFilterOption(
                  key: Key('activity.option.${o.term.raw}'),
                  label: o.label,
                  note: o.note,
                  leading: o.leading,
                  selected: terms.contains(o.term),
                  excluded: terms.contains(o.term.flipped),
                  excludeLabel: l10n.activityExclude(o.label),
                  onTap: () => notifier.edit(
                    (e) => terms.contains(o.term)
                        ? ActivityExpr.remove(e, o.term)
                        : ActivityExpr.add(e, o.term),
                  ),
                  onExclude: () => notifier.edit(
                    (e) => terms.contains(o.term.flipped)
                        ? ActivityExpr.remove(e, o.term.flipped)
                        : ActivityExpr.add(e, o.term.flipped),
                  ),
                ),
            ],
          ],
          if (sections.isEmpty && !facets.isLoading)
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

/// The time control: the last hour, day, week or month, any time, or a
/// range of days read in the reader's zone.
class ActivityTimeSheet extends ConsumerWidget {
  /// The sheet.
  const ActivityTimeSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = context.times.style;
    final expr = ref.watch(activityExpressionProvider);
    final notifier = ref.read(activityExpressionProvider.notifier);
    final since = ActivityExpr.since(expr);
    final until = ActivityExpr.until(expr);
    void pick(String? s, String? u) {
      notifier.edit((e) => ActivityExpr.window(e, since: s, until: u));
      Navigator.of(context).pop();
    }

    Future<void> range() async {
      final now = DateTime.now();
      final today = style.day(now);
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2000),
        lastDate: today,
        initialDateRange: DateTimeRange(
          start: today.subtract(const Duration(days: 6)),
          end: today,
        ),
      );
      if (picked == null) return;
      final from = style.fromWall(picked.start);
      final to = style
          .fromWall(
            DateTime(picked.end.year, picked.end.month, picked.end.day + 1),
          )
          .subtract(const Duration(seconds: 1));
      pick(ActivityExpr.instant(from), ActivityExpr.instant(to));
    }

    return TixSheetBody(
      title: l10n.activityTime,
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final age in ActivityExpr.ages)
            _TimeChoice(
              key: Key('activity.time.$age'),
              label: activityAgeLabel(l10n, age),
              selected: since == age && until == null,
              onTap: () => pick(age, null),
            ),
          _TimeChoice(
            key: const Key('activity.time.any'),
            label: l10n.activityAnyTime,
            selected: since == null && until == null,
            onTap: () => pick(null, null),
          ),
          _TimeChoice(
            key: const Key('activity.time.range'),
            label: since != null && until != null
                ? '${l10n.activityCustomRange}: '
                      '${activityTimeValue(l10n, style, since)} - '
                      '${activityTimeValue(l10n, style, until)}'
                : '${l10n.activityCustomRange}…',
            selected: since != null && until != null,
            onTap: range,
          ),
        ],
      ),
    );
  }
}

/// One choice of the time control.
class _TimeChoice extends StatelessWidget {
  const _TimeChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    return ListTile(
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected ? t.accent : t.muted,
      ),
      title: Text(label),
      onTap: onTap,
    );
  }
}
