// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/clock/clock.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/session/people.dart';
import 'package:tix_mobile/src/data/repositories/token_repository.dart';
import 'package:tix_mobile/src/features/tokens/application/tokens.dart';

/// Opens the form that issues a token for [actorId] (the caller when null),
/// then shows the value once.
Future<void> showIssueTokenSheet(
  BuildContext context, {
  required String? actorId,
}) async {
  final issued = await showTixSheet<IssuedToken>(
    context,
    builder: (_) => IssueTokenSheet(actorId: actorId),
  );
  if (issued != null && context.mounted) {
    await showTixSheet<void>(
      context,
      dismissible: false,
      builder: (_) => TokenValueSheet(name: issued.name, value: issued.token),
    );
  }
}

/// Opens the sheet that rotates [token], listed under [actorId], then shows
/// the new value once, or says the app now connects with it.
///
/// [owner] names whose it is when [other] says it is not the caller's.
Future<void> showRotateTokenSheet(
  BuildContext context, {
  required APIToken token,
  required String? actorId,
  required String owner,
  required bool other,
}) async {
  final navigator = Navigator.of(context);
  final rotated = await showTixSheet<TokenRotation>(
    context,
    builder: (_) => RotateTokenSheet(
      token: token,
      actorId: actorId,
      owner: owner,
      other: other,
    ),
  );
  if (rotated == null || !navigator.mounted) return;
  final value = rotated.value;
  final l10n = navigator.context.l10n;
  if (value == null) {
    showTixToast(navigator.context, l10n.tokensRotatedConnection(rotated.name));
    return;
  }
  await showTixSheet<void>(
    navigator.context,
    dismissible: false,
    builder: (_) => TokenValueSheet(
      name: rotated.name,
      value: value,
      rotated: true,
      note: rotated.connection ? l10n.tokensRotatedUnsaved : null,
    ),
  );
}

/// The rotate-a-token form: who it is, and how long the old value lasts.
class RotateTokenSheet extends ConsumerStatefulWidget {
  /// Rotates [token] in the listing of [actorId].
  const RotateTokenSheet({
    required this.token,
    required this.actorId,
    required this.owner,
    required this.other,
    super.key,
  });

  /// The token to replace.
  final APIToken token;

  /// The listing it is in.
  final String? actorId;

  /// Whose it is, by name.
  final String owner;

  /// Whether it is somebody else's.
  final bool other;

  @override
  ConsumerState<RotateTokenSheet> createState() => _RotateTokenSheetState();
}

class _RotateTokenSheetState extends ConsumerState<RotateTokenSheet> {
  String _grace = tokenRotateGraces.first;
  var _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final rotated = await ref
          .read(tokensProvider(widget.actorId).notifier)
          .rotate(widget.token, grace: _grace);
      if (mounted) Navigator.of(context).pop(rotated);
    } on TixException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(context.l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final name = widget.token.name;
    final mine = ref.watch(currentAccessProvider).value?.me.tokenId;
    return TixSheetBody(
      title: l10n.tokensRotateTitle(name),
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('tokens.rotate.submit'),
          label: widget.other
              ? l10n.tokensRotateNamedOther(name, widget.owner)
              : l10n.tokensRotateNamed(name),
          busy: _busy,
          onPressed: _submit,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  [
                    l10n.tokensRotateBody,
                    if (widget.other) l10n.tokensRotateOther(widget.owner),
                    if (mine == widget.token.id) l10n.tokensRotateConnection,
                  ].join(' '),
                ),
              ),
              InfoTip(l10n.tokensRotateInfo, size: 32),
            ],
          ),
          const SizedBox(height: TixSpace.s4),
          Row(
            children: [
              Text(l10n.tokensRotateGrace, style: theme.textTheme.titleMedium),
              InfoTip(l10n.tokensRotateGraceInfo, size: 32),
            ],
          ),
          const SizedBox(height: TixSpace.s2),
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            children: [
              for (final g in tokenRotateGraces)
                ChoiceChip(
                  key: Key('tokens.grace.$g'),
                  label: Text(_graceLabel(l10n, g)),
                  selected: _grace == g,
                  onSelected: (_) => setState(() => _grace = g),
                ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: TixSpace.s3),
            Text(
              _error!,
              key: const Key('tokens.rotate.error'),
              style: TextStyle(color: context.tix.danger),
            ),
          ],
        ],
      ),
    );
  }

  static String _graceLabel(AppLocalizations l10n, String grace) =>
      switch (grace) {
        '10m' => l10n.tokensGrace10m,
        '1h' => l10n.tokensGrace1h,
        '24h' => l10n.tokensGrace24h,
        _ => l10n.tokensGraceNow,
      };
}

/// The issue-a-token form: a name, scopes the caller holds, an expiry.
class IssueTokenSheet extends ConsumerStatefulWidget {
  /// Issues into the listing of [actorId], the form starting on
  /// [initialName] and [initialScopes].
  const IssueTokenSheet({
    required this.actorId,
    this.initialName = '',
    this.initialScopes = const [],
    super.key,
  });

  /// The listing the token joins.
  final String? actorId;

  /// The name the form starts with.
  final String initialName;

  /// The scopes the form starts with.
  final List<String> initialScopes;

  @override
  ConsumerState<IssueTokenSheet> createState() => _IssueTokenSheetState();
}

class _IssueTokenSheetState extends ConsumerState<IssueTokenSheet> {
  late final _name = TextEditingController(text: widget.initialName);
  late final _scopes = <String>{...widget.initialScopes};
  String _expiry = defaultTokenExpiry;
  VisibilityMode _visibility = VisibilityMode.grant;
  var _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final now = ref.read(clockProvider)();
    final choice = tokenExpiries.firstWhere((e) => e.key == _expiry);
    try {
      final issued = await ref
          .read(tokensProvider(widget.actorId).notifier)
          .issue(
            name: _name.text,
            scopes: [..._scopes],
            expiresAt: choice.from(now),
            visibility: _visibility == VisibilityMode.grant
                ? null
                : _visibility,
          );
      if (mounted) Navigator.of(context).pop(issued);
    } on TixException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = errorMessage(context.l10n, e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final access = ref.watch(currentAccessProvider).value;
    final theme = Theme.of(context);
    bool held(String s) => access?.can(s) ?? false;
    return TixSheetBody(
      title: l10n.tokensIssue,
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('tokens.submit'),
          label: l10n.tokensIssueButton,
          busy: _busy,
          onPressed: _name.text.trim().isEmpty || _scopes.isEmpty
              ? null
              : _submit,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TixTextField(
            label: l10n.tokensName,
            controller: _name,
            fieldKey: const Key('tokens.name'),
            help: l10n.tokensNameHelp,
            autofocus: true,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: TixSpace.s4),
          Text(l10n.tokensScopes, style: theme.textTheme.titleMedium),
          const SizedBox(height: TixSpace.s2),
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            children: [
              for (final MapEntry(key: id, value: scopes)
                  in Scopes.presets.entries)
                if (scopes.every(held))
                  ActionChip(
                    key: Key('tokens.preset.$id'),
                    avatar: const Icon(Icons.auto_awesome_outlined, size: 16),
                    label: Text(_presetName(l10n, id)),
                    tooltip: _presetNote(l10n, id),
                    onPressed: () => setState(
                      () => _scopes
                        ..clear()
                        ..addAll(scopes),
                    ),
                  ),
            ],
          ),
          if (access?.canAll ?? false)
            CheckboxListTile(
              key: const Key('tokens.scope.*'),
              contentPadding: EdgeInsets.zero,
              value: _scopes.contains(Scopes.all),
              onChanged: (v) => setState(
                () => v! ? _scopes.add(Scopes.all) : _scopes.remove(Scopes.all),
              ),
              title: Text(
                Scopes.all,
                style: tixMono(context, size: TixText.sm),
              ),
              subtitle: Text(l10n.scopeAll),
            ),
          for (final MapEntry(key: group, value: scopes)
              in Scopes.groups.entries) ...[
            const SizedBox(height: TixSpace.s2),
            Text(_groupName(l10n, group), style: theme.textTheme.labelLarge),
            for (final s in scopes)
              CheckboxListTile(
                key: Key('tokens.scope.$s'),
                contentPadding: EdgeInsets.zero,
                dense: true,
                value: _scopes.contains(s),
                onChanged: held(s)
                    ? (v) => setState(
                        () => v! ? _scopes.add(s) : _scopes.remove(s),
                      )
                    : null,
                title: Text(s, style: tixMono(context, size: TixText.sm)),
                subtitle: Text(
                  held(s) ? scopeNote(l10n, s) : l10n.tokensNotHeld,
                ),
              ),
          ],
          const SizedBox(height: TixSpace.s3),
          Row(
            children: [
              Text(l10n.tokensExpiry, style: theme.textTheme.titleMedium),
              InfoTip(l10n.tokensExpiryInfo, size: 32),
            ],
          ),
          const SizedBox(height: TixSpace.s2),
          Wrap(
            spacing: TixSpace.s2,
            runSpacing: TixSpace.s2,
            children: [
              for (final e in tokenExpiries)
                ChoiceChip(
                  key: Key('tokens.expiry.${e.key}'),
                  label: Text(
                    e.days == 0
                        ? l10n.tokensNever
                        : e.days == 365
                        ? l10n.peopleYear
                        : l10n.peopleDays(e.days),
                  ),
                  selected: _expiry == e.key,
                  onSelected: (_) => setState(() => _expiry = e.key),
                ),
            ],
          ),
          if (access?.visibilityOn ?? false) ...[
            const SizedBox(height: TixSpace.s3),
            Row(
              children: [
                Text(l10n.tokensVisibility, style: theme.textTheme.titleMedium),
                InfoTip(l10n.tokensVisibilityInfo, size: 32),
              ],
            ),
            const SizedBox(height: TixSpace.s2),
            TixChoices<VisibilityMode>(
              key: const Key('tokens.visibility'),
              choices: [
                for (final m in VisibilityMode.values)
                  TixChoice(m, visibilityModeLabel(l10n, m)),
              ],
              selected: _visibility,
              onSelected: (m) => setState(() => _visibility = m),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: TixSpace.s3),
            Text(_error!, style: TextStyle(color: context.tix.danger)),
          ],
        ],
      ),
    );
  }

  static String _presetName(AppLocalizations l10n, String id) =>
      id == 'agent' ? l10n.tokensPresetAgent : l10n.tokensPresetRead;

  static String _presetNote(AppLocalizations l10n, String id) =>
      id == 'agent' ? l10n.tokensPresetAgentNote : l10n.tokensPresetReadNote;

  static String _groupName(AppLocalizations l10n, String id) => switch (id) {
    'tasks' => l10n.scopeGroupTasks,
    'projects' => l10n.scopeGroupProjects,
    'workflows' => l10n.scopeGroupWorkflows,
    'comments' => l10n.scopeGroupComments,
    'events' => l10n.scopeGroupEvents,
    'admin' => l10n.scopeGroupAdmin,
    'provisioning' => l10n.scopeGroupProvisioning,
    _ => l10n.scopeGroupAccount,
  };
}

/// What [scope] allows, in one line.
String scopeNote(AppLocalizations l10n, String scope) => switch (scope) {
  Scopes.taskRead => l10n.scopeTaskRead,
  Scopes.taskWrite => l10n.scopeTaskWrite,
  Scopes.taskTransition => l10n.scopeTaskTransition,
  Scopes.taskClaim => l10n.scopeTaskClaim,
  Scopes.taskDelete => l10n.scopeTaskDelete,
  Scopes.taskReclaim => l10n.scopeTaskReclaim,
  Scopes.taskApprove => l10n.scopeTaskApprove,
  Scopes.projectRead => l10n.scopeProjectRead,
  Scopes.projectWrite => l10n.scopeProjectWrite,
  Scopes.workflowRead => l10n.scopeWorkflowRead,
  Scopes.workflowWrite => l10n.scopeWorkflowWrite,
  Scopes.commentWrite => l10n.scopeCommentWrite,
  Scopes.artifactWrite => l10n.scopeArtifactWrite,
  Scopes.eventSubscribe => l10n.scopeEventSubscribe,
  Scopes.userAdmin => l10n.scopeUserAdmin,
  Scopes.totpAdmin => l10n.scopeTotpAdmin,
  Scopes.tokenAdmin => l10n.scopeTokenAdmin,
  Scopes.webhookAdmin => l10n.scopeWebhookAdmin,
  Scopes.tenantAdmin => l10n.scopeTenantAdmin,
  Scopes.syncAdmin => l10n.scopeSyncAdmin,
  Scopes.ssoAdmin => l10n.scopeSsoAdmin,
  Scopes.auditRead => l10n.scopeAuditRead,
  Scopes.export => l10n.scopeExport,
  Scopes.import => l10n.scopeImport,
  Scopes.globalAdmin => l10n.scopeGlobalAdmin,
  Scopes.accountRead => l10n.scopeAccountRead,
  Scopes.scimProvision => l10n.scopeScimProvision,
  _ => scope,
};

/// A token's value, shown once with Copy and a warning.
class TokenValueSheet extends StatelessWidget {
  /// Shows [value], the token [name]'s, issued or [rotated].
  const TokenValueSheet({
    required this.name,
    required this.value,
    this.rotated = false,
    this.note,
    super.key,
  });

  /// The token's name.
  final String name;

  /// Its value.
  final String value;

  /// Whether it replaces a rotated token rather than being newly issued.
  final bool rotated;

  /// A warning in place of the usual one.
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TixSheetBody(
      title: rotated
          ? l10n.tokensRotatedTitle(name)
          : l10n.tokensIssuedTitle(name),
      actions: [
        TixButton.primary(
          key: const Key('secret.done'),
          label: l10n.secretDone,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: OneTimeSecret(
        heading: l10n.tokensValue,
        note: note ?? l10n.tokensValueWarning,
        values: [value],
      ),
    );
  }
}
