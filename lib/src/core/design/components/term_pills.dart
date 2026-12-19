// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/tokens.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';

/// One term of a filter expression in words, as tix's activity filter bar
/// draws it: what it selects by, "not" when it excludes, the value with a
/// picture or a colour before it, and an x that removes only it.
///
/// Tapping the pill flips it between include and exclude when [onFlip] is
/// set; [bad] marks the term the server refused.
class TixTermPill extends StatelessWidget {
  /// A pill selecting [value] by [name].
  const TixTermPill({
    required this.name,
    required this.value,
    required this.onRemove,
    required this.removeLabel,
    this.negated = false,
    this.bad = false,
    this.leading,
    this.onFlip,
    this.flipLabel,
    super.key,
  });

  /// What it selects by: Person, Project, Kind.
  final String name;

  /// What it selects, in words.
  final String value;

  /// Whether it excludes.
  final bool negated;

  /// Whether the server refused it.
  final bool bad;

  /// A picture, an icon or a colour mark before the value.
  final Widget? leading;

  /// Flips it between include and exclude; null when it cannot be.
  final VoidCallback? onFlip;

  /// What a screen reader says the tap does.
  final String? flipLabel;

  /// Takes it out of the expression.
  final VoidCallback onRemove;

  /// What a screen reader says for the remove button.
  final String removeLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final fg = negated ? t.danger : t.accent;
    final border = bad ? t.danger : Colors.transparent;
    return Semantics(
      container: true,
      label: '$name: ${negated ? '${context.l10n.filterTermNot} ' : ''}$value',
      child: Container(
        constraints: const BoxConstraints(minHeight: TixSize.controlSmall),
        decoration: BoxDecoration(
          color: negated ? t.dangerSoft : t.accentSoft,
          border: Border.all(color: border, width: bad ? 1.5 : 1),
          borderRadius: BorderRadius.circular(TixRadius.pill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: InkWell(
                borderRadius: BorderRadius.circular(TixRadius.pill),
                onTap: onFlip,
                child: Tooltip(
                  message: flipLabel ?? '',
                  excludeFromSemantics: true,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: TixSpace.s2,
                      top: TixSpace.s1,
                      bottom: TixSpace.s1,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (bad) ...[
                          Icon(Icons.error_outline, size: 14, color: t.danger),
                          const SizedBox(width: TixSpace.s1),
                        ],
                        Text(
                          name,
                          style: TextStyle(
                            fontSize: TixText.xs2,
                            color: t.muted,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(width: TixSpace.s1),
                        if (negated) ...[
                          Text(
                            context.l10n.filterTermNot,
                            style: TextStyle(
                              fontSize: TixText.xs2,
                              fontWeight: FontWeight.w700,
                              color: t.danger,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(width: TixSpace.s1),
                        ],
                        if (leading != null) ...[
                          leading!,
                          const SizedBox(width: TixSpace.s1),
                        ],
                        Flexible(
                          child: Text(
                            value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: TixText.xs,
                              fontWeight: FontWeight.w600,
                              color: fg,
                              height: 1.3,
                              decoration: negated
                                  ? TextDecoration.lineThrough
                                  : null,
                              decorationColor: fg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            IconButton(
              tooltip: removeLabel,
              onPressed: onRemove,
              visualDensity: VisualDensity.compact,
              iconSize: 16,
              constraints: const BoxConstraints(
                minWidth: TixSize.controlSmall,
                minHeight: TixSize.controlSmall,
              ),
              padding: EdgeInsets.zero,
              icon: Icon(Icons.close, color: t.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// One choice in a filter menu: a picture or icon, the words, a note such
/// as the handle, and a button that excludes it instead. A check marks it
/// when it is in force, a slashed circle when it is excluded. Without
/// [onExclude] there is no exclude button, for filters that cannot exclude.
class TixFilterOption extends StatelessWidget {
  /// An option labelled [label].
  const TixFilterOption({
    required this.label,
    required this.onTap,
    this.onExclude,
    this.excludeLabel,
    this.note = '',
    this.leading,
    this.selected = false,
    this.excluded = false,
    super.key,
  });

  /// The words.
  final String label;

  /// A quieter word after it: a handle, a key, the value as tix writes it.
  final String note;

  /// A picture, icon or colour mark before it.
  final Widget? leading;

  /// Whether it is in force.
  final bool selected;

  /// Whether it is excluded.
  final bool excluded;

  /// Adds it, or takes it out when it is in force.
  final VoidCallback onTap;

  /// Excludes it, or takes the exclusion out; null when it cannot be.
  final VoidCallback? onExclude;

  /// What a screen reader says for the exclude button.
  final String? excludeLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TixRadius.md),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: TixSize.target),
          child: Row(
            children: [
              const SizedBox(width: TixSpace.s2),
              SizedBox(
                width: TixSpace.s5,
                child: Center(child: leading ?? const SizedBox.shrink()),
              ),
              const SizedBox(width: TixSpace.s3),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: label,
                        style: TextStyle(
                          color: excluded ? t.danger : t.ink,
                          fontWeight: selected || excluded
                              ? FontWeight.w600
                              : FontWeight.w400,
                          decoration: excluded
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (note.isNotEmpty)
                        TextSpan(
                          text: '  $note',
                          style: TextStyle(
                            color: t.muted,
                            fontSize: TixText.xs,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: TixText.sm),
                ),
              ),
              if (selected) Icon(Icons.check, size: 18, color: t.accent),
              if (onExclude case final exclude?)
                IconButton(
                  tooltip: excludeLabel,
                  isSelected: excluded,
                  onPressed: exclude,
                  icon: Icon(Icons.block, size: 18, color: t.muted),
                  selectedIcon: Icon(Icons.block, size: 18, color: t.danger),
                )
              else
                const SizedBox(width: TixSpace.s3),
            ],
          ),
        ),
      ),
    );
  }
}

/// The heading over one day of a feed: Today, Yesterday or the date,
/// sticking to the start edge in the muted small capitals tix uses.
class TixDayHeading extends StatelessWidget {
  /// Heads a day called [label].
  const TixDayHeading(this.label, {super.key});

  /// The day in words.
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    return Semantics(
      header: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          TixSpace.s4,
          TixSpace.s4,
          TixSpace.s4,
          TixSpace.s1,
        ),
        child: Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: TixText.xs2,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
            color: t.muted,
          ),
        ),
      ),
    );
  }
}

/// A quiet word on a feed row that narrows the feed to it: the kind, the
/// channel, a count that opens a run. A tap adds it, a long press excludes
/// it, as tix's row links do with Shift.
class TixMetaLink extends StatelessWidget {
  /// A link reading [label].
  const TixMetaLink({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.icon,
    this.tooltip,
    super.key,
  });

  /// The words.
  final String label;

  /// An icon before them.
  final IconData? icon;

  /// Adds the term, or opens what it names.
  final VoidCallback onTap;

  /// Adds the term excluded.
  final VoidCallback? onLongPress;

  /// What a screen reader says it does.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final body = InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      borderRadius: BorderRadius.circular(TixRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TixSize.controlSmall),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: TixSpace.s1),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: t.muted),
                const SizedBox(width: 2),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: TixText.xs,
                    color: t.muted,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(button: true, hint: tooltip, child: body);
  }
}
