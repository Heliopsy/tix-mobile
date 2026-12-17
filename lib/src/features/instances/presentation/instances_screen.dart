// SPDX-License-Identifier: AGPL-3.0-or-later

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tix_mobile/src/core/design/design.dart';
import 'package:tix_mobile/src/core/l10n/l10n.dart';
import 'package:tix_mobile/src/core/offline/outbox.dart';
import 'package:tix_mobile/src/core/offline/unsent_warning.dart';
import 'package:tix_mobile/src/core/platform/files.dart';
import 'package:tix_mobile/src/core/router/router.dart';
import 'package:tix_mobile/src/core/session/local.dart';
import 'package:tix_mobile/src/core/session/session.dart';
import 'package:tix_mobile/src/core/widgets/refused_mark.dart';
import 'package:tix_mobile/src/core/widgets/sync_findings_note.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/features/instances/presentation/rename_sheet.dart';

/// Every saved instance with its connections.
class InstancesScreen extends ConsumerWidget {
  /// Creates the screen.
  const InstancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final directory = ref.watch(contextDirectoryProvider);
    final active = ref.watch(sessionControllerProvider).value?.connection.id;
    void add() => context.go(Routes.addServer);
    return CommandScope(
      commands: [
        for (final g in directory.groups)
          TixCommand(
            id: 'instances.rename.${g.instance.id}',
            label: l10n.renameInstanceCommand(g.instance.name),
            keywords: '${l10n.rename} ${g.instance.location}',
            group: l10n.instancesTitle,
            icon: Icons.edit_outlined,
            run: () => renameInstance(context, ref, g.instance),
          ),
      ],
      child: TixPage(
        title: l10n.instancesTitle,
        primaryAction: TixAction(
          key: const Key('instances.add'),
          label: l10n.addInstance,
          icon: Icons.add,
          onPressed: add,
        ),
        body: directory.groups.isEmpty
            ? EmptyState(
                icon: Icons.dns_outlined,
                title: l10n.instancesEmpty,
                body: l10n.instancesEmptyBody,
              )
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  TixSpace.s4,
                  TixSpace.s2,
                  TixSpace.s4,
                  96,
                ),
                children: [
                  for (final g in directory.groups)
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: TixMeasure.form,
                        ),
                        child: InstanceCard(
                          group: g,
                          activeConnectionId: active,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Asks for a new name for [instance] and saves it on this device.
Future<void> renameInstance(
  BuildContext context,
  WidgetRef ref,
  Instance instance,
) async {
  final name = await showRenameInstanceSheet(context, current: instance.name);
  if (name == null || name == instance.name) return;
  await ref
      .read(sessionControllerProvider.notifier)
      .renameInstance(instance.id, name);
}

enum _InstanceAction { rename, addConnection, export, remove }

enum _ConnectionAction { use, rename, pin, unpin, reconnect, rotate, remove }

/// One instance and its connections, with what can be done to them.
class InstanceCard extends ConsumerWidget {
  /// Draws [group], marking [activeConnectionId].
  const InstanceCard({
    required this.group,
    required this.activeConnectionId,
    super.key,
  });

  /// The instance and its connections.
  final InstanceGroup group;

  /// The active connection, if any.
  final String? activeConnectionId;

  Future<void> _onInstance(
    BuildContext context,
    WidgetRef ref,
    _InstanceAction action,
  ) async {
    final l10n = context.l10n;
    final instance = group.instance;
    switch (action) {
      case _InstanceAction.rename:
        await renameInstance(context, ref, instance);
      case _InstanceAction.addConnection:
        context.go(Routes.addConnection(instance.id));
      case _InstanceAction.export:
        final box = context.findRenderObject() as RenderBox?;
        final origin = box == null
            ? null
            : box.localToGlobal(Offset.zero) & box.size;
        final done = await ref
            .read(sessionControllerProvider.notifier)
            .exportLocal(instance.id, origin: origin);
        if (done && context.mounted) {
          showTixToast(context, l10n.databaseExported);
        }
      case _InstanceAction.remove:
        final unsent = await ref
            .read(outboxSyncProvider.notifier)
            .unsentForInstance(instance.id);
        if (!context.mounted) return;
        final ok = await confirmDestructive(
          context,
          title: l10n.removeInstance,
          body: withUnsentWarning(
            l10n,
            l10n.removeInstanceBody(instance.name),
            unsent,
          ),
          action: l10n.remove,
        );
        if (ok) {
          await ref
              .read(sessionControllerProvider.notifier)
              .removeInstance(instance.id);
        }
    }
  }

  Future<void> _onConnection(
    BuildContext context,
    WidgetRef ref,
    Connection c,
    _ConnectionAction action,
  ) async {
    final l10n = context.l10n;
    final session = ref.read(sessionControllerProvider.notifier);
    switch (action) {
      case _ConnectionAction.use:
        await session.activate(c.ref);
      case _ConnectionAction.rename:
        final label = await showRelabelConnectionSheet(
          context,
          current: c.label,
          fallback: connectionTitle(c.copyWith(label: '')),
        );
        if (label == null || label == c.label) return;
        await session.relabelConnection(c.id, label);
      case _ConnectionAction.pin:
        await session.setPinned(c.id, pinned: true);
      case _ConnectionAction.unpin:
        await session.setPinned(c.id, pinned: false);
      case _ConnectionAction.reconnect:
        context.go(Routes.reconnect(c.id));
      case _ConnectionAction.rotate:
        final ok = await confirmDestructive(
          context,
          title: l10n.rotateToken,
          body: l10n.rotateTokenBody(connectionTitle(c)),
          action: l10n.rotateToken,
        );
        if (!ok || !context.mounted) return;
        try {
          final unsaved = await session.rotateToken(c.id);
          if (!context.mounted) return;
          if (unsaved == null) {
            showTixToast(context, l10n.tokenRotated);
          } else {
            await showTixSheet<void>(
              context,
              dismissible: false,
              builder: (context) => UnsavedTokenSheet(token: unsaved),
            );
          }
        } on Object catch (e) {
          if (context.mounted) {
            showTixToast(context, errorMessage(l10n, e), tone: TixTone.danger);
          }
        }
      case _ConnectionAction.remove:
        final unsent = await ref
            .read(outboxSyncProvider.notifier)
            .unsentForConnection(c.id);
        if (!context.mounted) return;
        final ok = await confirmDestructive(
          context,
          title: l10n.removeConnection,
          body: withUnsentWarning(
            l10n,
            l10n.removeConnectionBody(connectionTitle(c)),
            unsent,
          ),
          action: l10n.remove,
        );
        if (ok) await session.removeConnection(c.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final instance = group.instance;
    final local = instance.kind == InstanceKind.local;
    final copy =
        local &&
        !instance.inPlace &&
        !ref.watch(filePickingProvider).opensInPlace;
    return Card(
      key: Key('instances.instance.${instance.id}'),
      margin: const EdgeInsets.only(bottom: TixSpace.s3),
      child: Column(
        children: [
          ListTile(
            leading: TixAvatar(
              label: instance.name,
              icon: local ? Icons.storage : Icons.cloud_outlined,
            ),
            title: Text(
              instance.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              copy
                  ? '${l10n.localCopyNote} · ${instance.location}'
                  : instance.inPlace
                  ? '${l10n.localInstanceInPlaceNote} · ${instance.location}'
                  : instance.location,
            ),
            trailing: PopupMenuButton<_InstanceAction>(
              key: Key('instances.instance.${instance.id}.menu'),
              onSelected: (a) => _onInstance(context, ref, a),
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: _InstanceAction.rename,
                  child: Text(l10n.rename),
                ),
                PopupMenuItem(
                  value: _InstanceAction.addConnection,
                  child: Text(local ? l10n.openTenant : l10n.addConnection),
                ),
                if (copy)
                  PopupMenuItem(
                    value: _InstanceAction.export,
                    child: Text(l10n.exportDatabase),
                  ),
                PopupMenuItem(
                  value: _InstanceAction.remove,
                  child: Text(
                    l10n.removeInstance,
                    style: TextStyle(color: context.tix.danger),
                  ),
                ),
              ],
            ),
          ),
          if (local) LocalEngineRow(instance: instance),
          const Divider(height: 1),
          for (final c in group.connections)
            ListTile(
              key: Key('instances.connection.${c.id}'),
              leading: Icon(
                c.id == activeConnectionId
                    ? Icons.check_circle
                    : c.kind == ConnectionKind.token
                    ? Icons.key
                    : Icons.person_outline,
              ),
              selected: c.id == activeConnectionId,
              title: Text(connectionTitle(c)),
              subtitle: c.refused
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(connectionSummary(l10n, c)),
                        RefusedMark(connection: c),
                      ],
                    )
                  : Text(connectionSummary(l10n, c)),
              onTap: c.refused
                  ? () => _onConnection(
                      context,
                      ref,
                      c,
                      _ConnectionAction.reconnect,
                    )
                  : c.id == activeConnectionId
                  ? null
                  : () => _onConnection(context, ref, c, _ConnectionAction.use),
              trailing: PopupMenuButton<_ConnectionAction>(
                key: Key('instances.connection.${c.id}.menu'),
                onSelected: (a) => _onConnection(context, ref, c, a),
                itemBuilder: (_) => [
                  if (c.id != activeConnectionId)
                    PopupMenuItem(
                      value: _ConnectionAction.use,
                      child: Text(l10n.useConnection),
                    ),
                  PopupMenuItem(
                    value: _ConnectionAction.rename,
                    child: Text(l10n.rename),
                  ),
                  if (c.kind == ConnectionKind.signIn)
                    PopupMenuItem(
                      value: c.pinned
                          ? _ConnectionAction.unpin
                          : _ConnectionAction.pin,
                      child: Text(c.pinned ? l10n.makeSwitchable : l10n.pin),
                    ),
                  if (c.kind == ConnectionKind.signIn || c.refused)
                    PopupMenuItem(
                      value: _ConnectionAction.reconnect,
                      child: Text(l10n.signInAgain),
                    ),
                  if (c.kind == ConnectionKind.token && !local)
                    PopupMenuItem(
                      value: _ConnectionAction.rotate,
                      child: Text(l10n.rotateToken),
                    ),
                  PopupMenuItem(
                    value: _ConnectionAction.remove,
                    child: Text(
                      l10n.removeConnection,
                      style: TextStyle(color: context.tix.danger),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// A local instance's engine: running or stopped, the file it serves when
/// that is not the one the card names, a Stop button while it runs, and
/// what was found next to a file used in place.
class LocalEngineRow extends ConsumerWidget {
  /// Shows the engine of [instance].
  const LocalEngineRow({required this.instance, super.key});

  /// The local instance.
  final Instance instance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status =
        ref.watch(localEngineStatusesProvider).value?[instance.id] ??
        const LocalEngineStatus();
    final running = status.state == LocalEngineState.running;
    final label = switch (status.state) {
      LocalEngineState.running => l10n.localInstanceEngineRunning(
        Uri.parse(status.baseUrl).authority,
      ),
      LocalEngineState.starting => l10n.localInstanceEngineStarting,
      LocalEngineState.resting => l10n.localInstanceEngineResting,
      LocalEngineState.stopped => l10n.localInstanceEngineStopped,
    };
    return Column(
      key: Key('instances.engine.${instance.id}'),
      children: [
        ListTile(
          leading: Icon(
            running ? Icons.play_circle_outline : Icons.pause_circle_outline,
            color: running ? context.tix.ok : context.tix.muted,
          ),
          title: Text(label, key: Key('instances.engine.${instance.id}.state')),
          subtitle: status.dbPath.isEmpty || status.dbPath == instance.dbPath
              ? null
              : Text(status.dbPath),
          trailing: running
              ? TixButton(
                  key: Key('instances.engine.${instance.id}.stop'),
                  label: l10n.localInstanceEngineStop,
                  icon: Icons.stop,
                  size: TixButtonSize.small,
                  onPressed: () =>
                      ref.read(localEnginesProvider).rest(instance.id),
                )
              : null,
        ),
        if (instance.inPlace)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TixSpace.s4),
            child: SyncFindingsNote(findings: status.findings),
          ),
      ],
    );
  }
}

/// What a person calls connection [c]: its label, else its handle or email.
String connectionTitle(Connection c) => c.label.isNotEmpty
    ? c.label
    : c.handle.isNotEmpty
    ? '@${c.handle}'
    : c.email;

/// Tenant, kind and whether it follows tenants, in a line.
String connectionSummary(AppLocalizations l10n, Connection c) => [
  if (c.tenantKey.isNotEmpty) c.tenantLabel,
  if (c.label.isNotEmpty && c.handle.isNotEmpty) '@${c.handle}',
  if (c.kind == ConnectionKind.token) l10n.methodToken,
  if (c.kind == ConnectionKind.signIn && c.email.isEmpty) l10n.methodSignIn,
  if (c.kind == ConnectionKind.signIn && c.email.isNotEmpty) c.email,
  if (c.switchable) l10n.switchable else l10n.pinned,
].join(' · ');

/// A rotated token secure storage would not take, shown once so the person
/// can copy it before the old one stops. It lives only in this sheet.
class UnsavedTokenSheet extends StatelessWidget {
  /// Shows [token].
  const UnsavedTokenSheet({required this.token, super.key});

  /// The new token.
  final String token;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TixSheetBody(
      title: l10n.tokenUnsavedTitle,
      actions: [
        TixButton.primary(
          key: const Key('unsavedToken.done'),
          label: l10n.tokenUnsavedDone,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
      child: OneTimeSecret(
        heading: l10n.tokenUnsavedHeading,
        note: l10n.tokenUnsavedNote,
        values: [token],
      ),
    );
  }
}
