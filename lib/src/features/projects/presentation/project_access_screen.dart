// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/widgets/async_body.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/project_rights.dart';
import 'package:tix_mobile/src/features/projects/application/project_access.dart';

/// The label of the project role [role].
String projectRoleLabel(AppLocalizations l10n, ProjectRole role) =>
    switch (role) {
      ProjectRole.none => l10n.projectRoleNone,
      ProjectRole.viewer => l10n.projectRoleViewer,
      ProjectRole.member => l10n.projectRoleMember,
      ProjectRole.maintainer => l10n.projectRoleMaintainer,
      ProjectRole.manager => l10n.projectRoleManager,
    };

String _roleHelp(AppLocalizations l10n, ProjectRole role) => switch (role) {
  ProjectRole.none => l10n.projectRoleNoneHelp,
  ProjectRole.viewer => l10n.projectRoleViewerHelp,
  ProjectRole.member => l10n.projectRoleMemberHelp,
  ProjectRole.maintainer => l10n.projectRoleMaintainerHelp,
  ProjectRole.manager => l10n.projectRoleManagerHelp,
};

/// Who may use the project [projectKey]: its restriction and its grants,
/// for a manager of it. The server decides who may change them.
class ProjectAccessScreen extends ConsumerWidget {
  /// The access of the project [projectKey].
  const ProjectAccessScreen({required this.projectKey, super.key});

  /// The project's key.
  final String projectKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final provider = projectAccessGrantsProvider(projectKey);
    final access = ref.watch(provider);
    final grant = TixAction(
      key: const Key('access.grant'),
      label: l10n.projectAccessGrant,
      icon: Icons.add,
      onPressed: () => _grant(context, ref, projectKey),
    );
    return TixPage(
      title: l10n.projectAccessTitle,
      subtitle: projectKey,
      primaryAction: access.hasValue ? grant : null,
      body: AsyncBody(
        value: access,
        onRetry: () => ref.invalidate(provider),
        data: (a) => _Access(projectKey: projectKey, access: a, grant: grant),
      ),
    );
  }
}

Future<void> _grant(BuildContext context, WidgetRef ref, String key) async {
  final l10n = context.l10n;
  final done = await showTixSheet<(String, ProjectRole)>(
    context,
    builder: (_) => GrantSheet(projectKey: key),
  );
  if (done == null || !context.mounted) return;
  final (subject, role) = done;
  await _send(
    context,
    () => ref
        .read(projectAccessGrantsProvider(key).notifier)
        .grant(subject, role),
    l10n.projectAccessGranted(subject, projectRoleLabel(l10n, role)),
  );
}

Future<void> _send(
  BuildContext context,
  Future<void> Function() send,
  String done,
) async {
  final l10n = context.l10n;
  try {
    await send();
    if (context.mounted) showTixToast(context, done);
  } on TixException catch (e) {
    if (context.mounted) {
      showTixToast(context, errorDetail(l10n, e), tone: TixTone.danger);
    }
  }
}

class _Access extends ConsumerWidget {
  const _Access({
    required this.projectKey,
    required this.access,
    required this.grant,
  });

  final String projectKey;
  final ProjectAccess access;
  final TixAction grant;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final grants = access.grants;
    final notifier = ref.read(projectAccessGrantsProvider(projectKey).notifier);
    return ListView(
      key: const Key('access.list'),
      padding: const EdgeInsets.only(bottom: TixSpace.s7),
      children: [
        TixSection(
          title: l10n.projectAccessTitle,
          children: [
            TixSwitchRow(
              key: const Key('access.restricted'),
              title: l10n.projectAccessRestricted,
              subtitle: l10n.projectAccessRestrictedHelp,
              value: access.restricted,
              onChanged: (v) => _send(
                context,
                () => notifier.restrict(restricted: v),
                v
                    ? l10n.projectAccessRestrictedOn(projectKey)
                    : l10n.projectAccessRestrictedOff(projectKey),
              ),
            ),
          ],
        ),
        TixSection(
          title: l10n.projectAccessGrants,
          children: [
            if (grants.isEmpty)
              EmptyState(
                key: const Key('access.empty'),
                title: l10n.projectAccessEmpty,
                icon: Icons.lock_open,
                action: grant,
              )
            else
              for (final g in [
                ...grants.where((g) => !g.toGroup),
                ...grants.where((g) => g.toGroup),
              ])
                _GrantRow(projectKey: projectKey, grant: g),
          ],
        ),
      ],
    );
  }
}

class _GrantRow extends ConsumerWidget {
  const _GrantRow({required this.projectKey, required this.grant});

  final String projectKey;
  final ProjectGrant grant;

  String get _subject => grant.subject;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final role = grant.projectRole;
    final roleName = projectRoleLabel(l10n, role);
    final group = grant.toGroup;
    final name = group && grant.group.isNotEmpty ? grant.group : _subject;
    return ListTile(
      key: Key('access.grant.$_subject'),
      leading: Icon(group ? Icons.groups_outlined : Icons.person_outline),
      title: Text(name),
      subtitle: Text(group ? l10n.projectAccessGroupRow(roleName) : roleName),
      onTap: () => _changeRole(context, ref, role),
      trailing: TixButton.danger(
        key: Key('access.remove.$_subject'),
        label: l10n.projectAccessRemove,
        size: TixButtonSize.small,
        onPressed: () => _remove(context, ref),
      ),
    );
  }

  Future<void> _changeRole(
    BuildContext context,
    WidgetRef ref,
    ProjectRole current,
  ) async {
    final l10n = context.l10n;
    final role = await showTixSheet<ProjectRole>(
      context,
      builder: (_) => _RoleSheet(initial: current),
    );
    if (role == null || role == current || !context.mounted) return;
    await _send(
      context,
      () => ref
          .read(projectAccessGrantsProvider(projectKey).notifier)
          .grant(_subject, role),
      l10n.projectAccessGranted(_subject, projectRoleLabel(l10n, role)),
    );
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final ok = await confirmDestructive(
      context,
      title: l10n.projectAccessRemoveTitle(_subject),
      body: l10n.projectAccessRemoveBody,
      action: l10n.projectAccessRemove,
    );
    if (!ok || !context.mounted) return;
    await _send(
      context,
      () => ref
          .read(projectAccessGrantsProvider(projectKey).notifier)
          .ungrant(_subject),
      l10n.projectAccessRemoved(_subject),
    );
  }
}

/// Picks a project role, each with what it allows.
class ProjectRolePicker extends StatelessWidget {
  /// Shows [value], reporting a choice to [onChanged].
  const ProjectRolePicker({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// The role chosen.
  final ProjectRole value;

  /// Called with the new role.
  final ValueChanged<ProjectRole> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RadioGroup<ProjectRole>(
      groupValue: value,
      onChanged: (r) {
        if (r != null) onChanged(r);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.projectAccessRole,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          for (final r in ProjectRole.values)
            RadioListTile<ProjectRole>(
              key: Key('access.role.${r.value}'),
              value: r,
              contentPadding: EdgeInsets.zero,
              title: Text(projectRoleLabel(l10n, r)),
              subtitle: Text(_roleHelp(l10n, r)),
            ),
        ],
      ),
    );
  }
}

class _RoleSheet extends StatefulWidget {
  const _RoleSheet({required this.initial});

  final ProjectRole initial;

  @override
  State<_RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<_RoleSheet> {
  late ProjectRole _role = widget.initial;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TixSheetBody(
      title: l10n.projectAccessChangeRole,
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('access.role.save'),
          label: l10n.peopleSave,
          onPressed: () => Navigator.of(context).pop(_role),
        ),
      ],
      child: ProjectRolePicker(
        value: _role,
        onChanged: (r) => setState(() => _role = r),
      ),
    );
  }
}

/// Picks who to grant a role in [projectKey] and which role, popping the
/// subject (a handle or `group:NAME`) and the role.
class GrantSheet extends ConsumerStatefulWidget {
  /// The form for the project [projectKey].
  const GrantSheet({required this.projectKey, super.key});

  /// The project's key.
  final String projectKey;

  @override
  ConsumerState<GrantSheet> createState() => _GrantSheetState();
}

class _GrantSheetState extends ConsumerState<GrantSheet> {
  var _group = false;
  var _query = '';
  String? _handle;
  final TextEditingController _groupName = TextEditingController();
  ProjectRole _role = ProjectRole.member;

  @override
  void initState() {
    super.initState();
    _groupName.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _groupName.dispose();
    super.dispose();
  }

  String? get _subject {
    if (!_group) return _handle;
    final name = _groupName.text.trim();
    return name.isEmpty ? null : '$groupSubjectPrefix$name';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final subject = _subject;
    return TixSheetBody(
      title: l10n.projectAccessGrantTitle(widget.projectKey),
      actions: [
        TixButton.quiet(
          label: l10n.cancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        TixButton.primary(
          key: const Key('grant.save'),
          label: l10n.projectAccessGrantButton,
          onPressed: subject == null
              ? null
              : () => Navigator.of(context).pop((subject, _role)),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            key: const Key('grant.kind'),
            showSelectedIcon: false,
            segments: [
              ButtonSegment(
                value: false,
                label: Text(l10n.projectAccessPerson),
                icon: const Icon(Icons.person_outline),
              ),
              ButtonSegment(
                value: true,
                label: Text(l10n.projectAccessGroup),
                icon: const Icon(Icons.groups_outlined),
              ),
            ],
            selected: {_group},
            onSelectionChanged: (s) => setState(() => _group = s.first),
          ),
          const SizedBox(height: TixSpace.s3),
          if (_group)
            TixTextField(
              fieldKey: const Key('grant.group'),
              label: l10n.projectAccessGroupName,
              controller: _groupName,
              help: l10n.projectAccessGroupHelp,
            )
          else
            _PersonPicker(
              query: _query,
              chosen: _handle,
              onQuery: (q) => setState(() => _query = q),
              onChosen: (h) => setState(() => _handle = h),
            ),
          const SizedBox(height: TixSpace.s3),
          ProjectRolePicker(
            value: _role,
            onChanged: (r) => setState(() => _role = r),
          ),
        ],
      ),
    );
  }
}

class _PersonPicker extends ConsumerWidget {
  const _PersonPicker({
    required this.query,
    required this.chosen,
    required this.onQuery,
    required this.onChosen,
  });

  final String query;
  final String? chosen;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onChosen;

  static const int _shown = 8;

  bool _matches(Actor a) {
    final q = query.trim().toLowerCase();
    return q.isEmpty ||
        a.handle.toLowerCase().contains(q) ||
        a.label.toLowerCase().contains(q);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actors = ref.watch(grantCandidatesProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TixSearchField(
          fieldKey: const Key('grant.search'),
          hint: l10n.projectAccessFindPerson,
          onChanged: onQuery,
        ),
        const SizedBox(height: TixSpace.s2),
        switch (actors) {
          AsyncData(:final value) => _matchesOf(l10n, value),
          AsyncError(:final error) => ErrorState(
            error: error,
            compact: true,
            onRetry: () => ref.invalidate(grantCandidatesProvider),
          ),
          _ => const SkeletonList(rows: 3, inline: true),
        },
      ],
    );
  }

  Widget _matchesOf(AppLocalizations l10n, List<Actor> all) {
    final found = all.where(_matches).take(_shown).toList();
    if (found.isEmpty) return Text(l10n.projectAccessNoMatch);
    return RadioGroup<String>(
      groupValue: chosen,
      onChanged: (h) {
        if (h != null) onChosen(h);
      },
      child: Column(
        children: [
          for (final a in found)
            RadioListTile<String>(
              key: Key('grant.actor.${a.handle}'),
              value: a.handle,
              contentPadding: EdgeInsets.zero,
              title: Text(a.label),
              subtitle: Text('@${a.handle}'),
            ),
        ],
      ),
    );
  }
}
