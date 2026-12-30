// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/theme.dart';
import 'package:tix_mobile/src/core/design/tokens.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/data/models/access_level.dart';

export 'package:tix_mobile/src/data/models/access_level.dart'
    show AccessLevel, VisibilityMode;

/// The name of [level] in the reader's language.
String accessLevelLabel(AppLocalizations l10n, AccessLevel level) =>
    switch (level) {
      AccessLevel.public => l10n.levelPublic,
      AccessLevel.internal => l10n.levelInternal,
      AccessLevel.confidential => l10n.levelConfidential,
      AccessLevel.restricted => l10n.levelRestricted,
    };

/// The name of [mode] in the reader's language.
String visibilityModeLabel(AppLocalizations l10n, VisibilityMode mode) =>
    switch (mode) {
      VisibilityMode.grant => l10n.visibilityGrant,
      VisibilityMode.claimable => l10n.visibilityClaimable,
      VisibilityMode.assigned => l10n.visibilityAssigned,
    };

/// A task's access level as tix's `.levelbadge` draws it: a small outlined
/// pill, muted for internal, in ink for confidential and filled with ink
/// for restricted, so the most sensitive work reads first. Public is the
/// quiet default and draws nothing unless [showPublic].
class LevelMark extends StatelessWidget {
  /// Marks [level].
  const LevelMark(this.level, {this.showPublic = false, super.key});

  /// The level.
  final AccessLevel level;

  /// Whether public is drawn too, as where a level is picked.
  final bool showPublic;

  @override
  Widget build(BuildContext context) {
    if (level == AccessLevel.public && !showPublic) {
      return const SizedBox.shrink();
    }
    final t = context.tix;
    final l10n = context.l10n;
    final (bg, fg, border) = switch (level) {
      AccessLevel.public => (Colors.transparent, t.muted, t.line),
      AccessLevel.internal => (Colors.transparent, t.muted, t.lineStrong),
      AccessLevel.confidential => (Colors.transparent, t.ink, t.lineStrong),
      AccessLevel.restricted => (t.ink, t.bg, t.ink),
    };
    final name = accessLevelLabel(l10n, level);
    return Tooltip(
      message: l10n.levelMarkTip(name),
      excludeFromSemantics: true,
      child: Semantics(
        label: l10n.levelMarkTip(name),
        excludeSemantics: true,
        child: Container(
          key: Key('mark.level.${level.value}'),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border),
            borderRadius: BorderRadius.circular(TixRadius.pill),
          ),
          child: Text(
            name,
            maxLines: 1,
            softWrap: false,
            style: TextStyle(
              fontSize: TixText.xs2,
              fontWeight: FontWeight.w600,
              color: fg,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

/// What an access explanation answers, as tix's `AccessVerdict` names it.
enum TixVerdict {
  /// The request would go through.
  allowed,

  /// The request would be refused (403).
  refused,

  /// The request would answer as if the task did not exist (404).
  hidden;

  /// The verdict named [value]; null for one this app does not know.
  static TixVerdict? parse(String value) {
    for (final v in values) {
      if (v.name == value.trim().toLowerCase()) return v;
    }
    return null;
  }
}

/// The verdict of an access explanation as a heading: a mark in ok for
/// allowed and in danger for refused and hidden, then [question].
class VerdictHeading extends StatelessWidget {
  /// Says [verdict] about [question].
  const VerdictHeading({
    required this.verdict,
    required this.question,
    super.key,
  });

  /// The answer.
  final TixVerdict verdict;

  /// What was asked, such as "read ops-3".
  final String question;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final l10n = context.l10n;
    final (fg, bg, icon, label) = switch (verdict) {
      TixVerdict.allowed => (
        t.ok,
        t.okSoft,
        Icons.check_circle_outline,
        l10n.verdictAllowed,
      ),
      TixVerdict.refused => (
        t.danger,
        t.dangerSoft,
        Icons.block,
        l10n.verdictRefused,
      ),
      TixVerdict.hidden => (
        t.danger,
        t.dangerSoft,
        Icons.visibility_off_outlined,
        l10n.verdictHidden,
      ),
    };
    return Semantics(
      header: true,
      label: l10n.verdictSays(label, question),
      excludeSemantics: true,
      child: Wrap(
        spacing: TixSpace.s2,
        runSpacing: TixSpace.s1,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            key: Key('verdict.${verdict.name}'),
            padding: const EdgeInsets.symmetric(
              horizontal: TixSpace.s2,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: bg,
              border: Border.all(color: fg),
              borderRadius: BorderRadius.circular(TixRadius.pill),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 14, color: fg),
                const SizedBox(width: TixSpace.s1),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: TixText.sm,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
          Text(question, style: tixMono(context, size: TixText.sm)),
        ],
      ),
    );
  }
}

/// What one factor did to an access decision, as tix's `FactorOutcome`
/// names it.
enum TixFactorOutcome {
  /// The check that let the request through.
  allows,

  /// A check that passed.
  passes,

  /// The check that refused.
  refuses,

  /// Context that decides nothing alone.
  notes,

  /// A factor whose feature flag is off.
  off;

  /// The outcome named [value], [notes] for one this app does not know.
  static TixFactorOutcome parse(String value) {
    for (final o in values) {
      if (o.name == value.trim().toLowerCase()) return o;
    }
    return notes;
  }
}

/// One factor of an access explanation, in the order the decision read
/// it: an outcome glyph and word, the factor's name in mono, what it found
/// and where that came from. A refusing factor is drawn in danger and one
/// that is off is muted, as tix's `.explainfactors` draws them.
class FactorRow extends StatelessWidget {
  /// Draws the factor [name] with [outcome], [summary] and [source].
  const FactorRow({
    required this.name,
    required this.outcome,
    this.summary = '',
    this.source = '',
    super.key,
  });

  /// What was read, such as `ceiling`.
  final String name;

  /// What it did.
  final TixFactorOutcome outcome;

  /// What it found, in a sentence.
  final String summary;

  /// Where the value came from.
  final String source;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final l10n = context.l10n;
    final (fg, icon, word) = switch (outcome) {
      TixFactorOutcome.allows => (t.ok, Icons.check, l10n.outcomeAllows),
      TixFactorOutcome.passes => (t.muted, Icons.check, l10n.outcomePasses),
      TixFactorOutcome.refuses => (t.danger, Icons.close, l10n.outcomeRefuses),
      TixFactorOutcome.notes => (
        t.muted,
        Icons.info_outline,
        l10n.outcomeNotes,
      ),
      TixFactorOutcome.off => (
        t.muted,
        Icons.remove_circle_outline,
        l10n.outcomeOff,
      ),
    };
    final off = outcome == TixFactorOutcome.off;
    final small = TextStyle(fontSize: TixText.xs, color: t.muted);
    return Semantics(
      label: [
        name,
        word,
        if (summary.isNotEmpty) summary,
        if (source.isNotEmpty) l10n.factorFrom(source),
      ].join(', '),
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: TixSize.target),
        padding: const EdgeInsets.symmetric(vertical: TixSpace.s2),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 16, color: fg),
            ),
            const SizedBox(width: TixSpace.s2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: TixSpace.s2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        name,
                        style: tixMono(context, size: TixText.sm).copyWith(
                          color: outcome == TixFactorOutcome.refuses
                              ? t.danger
                              : off
                              ? t.muted
                              : t.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        word,
                        style: TextStyle(
                          fontSize: TixText.xs,
                          fontWeight: FontWeight.w600,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                  if (summary.isNotEmpty)
                    Text(
                      summary,
                      style: TextStyle(
                        fontSize: TixText.sm,
                        color: off ? t.muted : t.ink,
                      ),
                    ),
                  if (source.isNotEmpty)
                    Text(l10n.factorFrom(source), style: small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The refusal of an access explanation: which factor refused, what it
/// found, and what would change it, set off by a danger rule as tix's
/// `.explainrefusal`.
class RefusalBlock extends StatelessWidget {
  /// The refusal by [factor] saying [summary], fixed by [fix].
  const RefusalBlock({
    required this.factor,
    required this.summary,
    this.fix = '',
    super.key,
  });

  /// The factor that refused.
  final String factor;

  /// What it found.
  final String summary;

  /// What would change it, empty when the server names nothing.
  final String fix;

  @override
  Widget build(BuildContext context) {
    final t = context.tix;
    final l10n = context.l10n;
    final label = TextStyle(
      fontSize: TixText.xs,
      fontWeight: FontWeight.w600,
      color: t.muted,
    );
    return Container(
      key: const Key('explain.refusal'),
      padding: const EdgeInsets.fromLTRB(
        TixSpace.s3,
        TixSpace.s1,
        TixSpace.s3,
        TixSpace.s1,
      ),
      decoration: BoxDecoration(
        border: BorderDirectional(start: BorderSide(color: t.danger, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.refusedBy(factor), style: label),
          Text(summary, style: const TextStyle(fontSize: TixText.md)),
          if (fix.isNotEmpty) ...[
            const SizedBox(height: TixSpace.s2),
            Text(l10n.wouldChangeIt, style: label),
            Text(
              fix,
              key: const Key('explain.fix'),
              style: const TextStyle(fontSize: TixText.md),
            ),
          ],
        ],
      ),
    );
  }
}
