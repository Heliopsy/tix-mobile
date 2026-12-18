// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:async';
import 'dart:ui' show Rect;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tix_mobile/src/core/clock/clock.dart';
import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/errors/tix_exception.dart';
import 'package:tix_mobile/src/core/logging/log.dart';
import 'package:tix_mobile/src/core/notifications/local_notifier.dart';
import 'package:tix_mobile/src/core/offline/outbox_owner.dart';
import 'package:tix_mobile/src/core/offline/sync.dart'
    show offlinePrefsRepositoryProvider;
import 'package:tix_mobile/src/core/platform/files.dart';
import 'package:tix_mobile/src/core/platform/widget_bridge.dart';
import 'package:tix_mobile/src/core/session/api.dart';
import 'package:tix_mobile/src/core/session/local.dart';
import 'package:tix_mobile/src/core/session/refused.dart';
import 'package:tix_mobile/src/core/session/signed_out.dart';
import 'package:tix_mobile/src/core/storage/providers.dart';
import 'package:tix_mobile/src/data/api/tix_api.dart';
import 'package:tix_mobile/src/data/cache/project_eviction.dart';
import 'package:tix_mobile/src/data/cache/response_cache.dart';
import 'package:tix_mobile/src/data/local/in_place.dart';
import 'package:tix_mobile/src/data/local/local_engine.dart';
import 'package:tix_mobile/src/data/local/local_wake.dart';
import 'package:tix_mobile/src/data/models/actor.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/data/models/membership.dart';
import 'package:tix_mobile/src/data/models/tenant_icon.dart';
import 'package:tix_mobile/src/data/offline/connection_jobs.dart';
import 'package:tix_mobile/src/data/offline/outbox.dart';
import 'package:tix_mobile/src/data/repositories/auth_repository.dart';
import 'package:tix_mobile/src/data/repositories/identity_repository.dart';
import 'package:tix_mobile/src/data/repositories/inbox_repository.dart';
import 'package:tix_mobile/src/data/repositories/instances_repository.dart';
import 'package:tix_mobile/src/data/repositories/projects_repository.dart';
import 'package:tix_mobile/src/data/repositories/task_detail_repository.dart';
import 'package:tix_mobile/src/data/repositories/task_list_repository.dart';
import 'package:tix_mobile/src/data/repositories/tasks_repository.dart';
import 'package:tix_mobile/src/data/repositories/view_prefs_repository.dart';
import 'package:tix_mobile/src/data/repositories/workflows_repository.dart';

part 'session.g.dart';

/// The saved instances and connections.
@Riverpod(keepAlive: true)
InstancesRepository instancesRepository(Ref ref) => InstancesRepository(
  ref.watch(keyValueStoreProvider),
  ref.watch(secretStoreProvider),
);

/// Server checks, sign-in and tenant switches.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    AuthRepository(ref.watch(tixApiFactoryProvider));

/// Confirms and records refused credentials, for the app and the widgets'
/// headless run alike.
@Riverpod(keepAlive: true)
RefusedCredentials refusedCredentials(Ref ref) => RefusedCredentials(
  instances: ref.watch(instancesRepositoryProvider),
  auth: ref.watch(authRepositoryProvider),
  jobs: ref.watch(connectionJobsProvider),
  notes: ref.watch(localNotesProvider),
  store: ref.watch(keyValueStoreProvider),
  now: ref.watch(clockProvider),
);

/// The active context: an instance, a connection and its tenant.
@immutable
class Session {
  /// Signs in to [instance] at [baseUrl] as [connection] with [credential].
  const Session({
    required this.instance,
    required this.connection,
    required this.baseUrl,
    required this.credential,
    this.problem,
  });

  /// The instance.
  final Instance instance;

  /// The connection and the tenant it targets.
  final Connection connection;

  /// Where the API answers: the remote address, or the engine's loopback.
  final String baseUrl;

  /// What every request presents.
  final Credential credential;

  /// Why the instance cannot be reached at all, such as an engine that
  /// would not start. Lists show it; the switcher still works.
  final TixException? problem;

  /// The context this session is.
  ContextRef get ref =>
      ContextRef(connectionId: connection.id, tenantKey: connection.tenantKey);

  /// This session with [connection] in place of its own.
  Session withConnection(Connection connection) => Session(
    instance: instance,
    connection: connection,
    baseUrl: baseUrl,
    credential: credential,
    problem: problem,
  );

  /// This session with [instance] in place of its own.
  Session withInstance(Instance instance) => Session(
    instance: instance,
    connection: connection,
    baseUrl: baseUrl,
    credential: credential,
    problem: problem,
  );

  /// This session presenting [credential] in place of its own.
  Session withCredential(Credential credential) => Session(
    instance: instance,
    connection: connection,
    baseUrl: baseUrl,
    credential: credential,
    problem: problem,
  );
}

/// The least time between two `whoami` reads made only to pick up a tenant's
/// new name or icon.
const identityRefreshInterval = Duration(minutes: 10);

/// The active session: null until someone connects, and again once the
/// server refuses a sign-in's session.
@Riverpod(keepAlive: true)
class SessionController extends _$SessionController {
  final _leaving = <String>{};
  bool _checking = false;
  DateTime? _identityReadAt;

  @override
  Future<Session?> build() async {
    final refusals = ref
        .read(credentialRefusalsProvider)
        .stream
        .listen(_refused);
    ref.onDispose(refusals.cancel);
    final repo = ref.watch(instancesRepositoryProvider);
    final engines = ref.read(localEnginesProvider);
    await repo.migrate();
    final active = repo.active();
    final connection = active == null
        ? null
        : repo.connection(active.connectionId);
    final instance = connection == null
        ? null
        : repo.instance(connection.instanceId);
    final secret = connection == null || connection.refused
        ? null
        : await repo.secret(connection);
    if (connection == null ||
        instance == null ||
        secret == null ||
        secret.isEmpty) {
      return null;
    }
    final credential = credentialOf(connection, secret);
    if (instance.kind == InstanceKind.remote) {
      await engines.stopAll();
      return _refreshed(
        Session(
          instance: instance,
          connection: connection,
          baseUrl: instance.baseUrl,
          credential: credential,
        ),
      );
    }
    ref.read(localEngineLifecycleProvider);
    final moved = engines.moved.listen((id) {
      if (id == instance.id) ref.invalidateSelf();
    });
    final renewed = engines.renewed.listen(repo.updateInstance);
    ref
      ..onDispose(moved.cancel)
      ..onDispose(renewed.cancel);
    try {
      final handle = await engines.ensure(instance);
      return _refreshed(
        Session(
          instance: instance,
          connection: connection,
          baseUrl: handle.baseUrl,
          credential: credential,
        ),
      );
    } on TixException catch (e) {
      return Session(
        instance: instance,
        connection: connection,
        baseUrl: '',
        credential: credential,
        problem: e,
      );
    }
  }

  /// The active connection while there is no session, when it is a sign-in
  /// or its credential was refused: the one the person is asked to sign in
  /// to again or give a new token. Null otherwise.
  String? awaitingSignIn() {
    if (state.value != null) return null;
    final repo = ref.read(instancesRepositoryProvider);
    final connection = repo.connection(repo.active()?.connectionId ?? '');
    if (connection == null) return null;
    return connection.kind == ConnectionKind.signIn || connection.refused
        ? connection.id
        : null;
  }

  /// Hears a `401` answered to [credential] by any client the app built.
  /// When it is the active remote connection's session or token, it checks
  /// once whether the server still accepts it before recording the refusal.
  void _refused(Credential credential) {
    final session = state.value;
    if (_checking ||
        session == null ||
        session.credential != credential ||
        session.instance.kind != InstanceKind.remote ||
        _leaving.contains(session.connection.id)) {
      return;
    }
    _checking = true;
    unawaited(_confirmRefused(session).whenComplete(() => _checking = false));
  }

  /// Records the refusal of [session]'s credential when `whoami` refuses it
  /// too, then drops the session. The connection, its instance, cache and
  /// outbox stay for signing in again or pasting a new token.
  Future<void> _confirmRefused(Session session) async {
    final refusals = ref.read(refusedCredentialsProvider);
    if (!await refusals.confirmed(session.baseUrl, session.credential)) return;
    if (!ref.mounted || state.value?.credential != session.credential) return;
    if (!await refusals.record(session.connection, session.credential)) return;
    if (!ref.mounted) return;
    ref.invalidateSelf();
    await future;
  }

  /// Marks the person as back for the active local instance: its engine
  /// starts again if it rested, and its idle timer starts over. Nothing for
  /// a remote instance.
  Future<void> wakeLocal() async {
    final session = state.value;
    if (session == null ||
        session.problem != null ||
        session.instance.kind != InstanceKind.local) {
      return;
    }
    try {
      await ref.read(localEnginesProvider).ensure(session.instance);
    } on TixException {
      // Best effort: the next request starts it again and reports the error.
      return;
    }
  }

  /// Reads `whoami` again for the active session, at most once per
  /// [identityRefreshInterval], so a tenant's name or icon changed elsewhere
  /// shows without signing in again. Called when the app comes back.
  Future<void> refreshIdentity() async {
    final session = state.value;
    if (session == null || session.problem != null || session.baseUrl.isEmpty) {
      return;
    }
    final now = ref.read(clockProvider)();
    final last = _identityReadAt;
    if (last != null &&
        !now.isBefore(last) &&
        now.difference(last) < identityRefreshInterval) {
      return;
    }
    _identityReadAt = now;
    await _refresh(session);
  }

  /// Starts a background `whoami` when the connection lacks its tenant or
  /// handle, or is a sign-in whose memberships may have changed.
  Session _refreshed(Session session) {
    final c = session.connection;
    if (c.tenantKey.isEmpty ||
        c.handle.isEmpty ||
        c.kind == ConnectionKind.signIn) {
      _identityReadAt = ref.read(clockProvider)();
      unawaited(_refresh(session));
    }
    return session;
  }

  Future<void> _refresh(Session session) async {
    if (!ref.mounted) return;
    final Actor me;
    try {
      me = await ref
          .read(authRepositoryProvider)
          .whoami(session.baseUrl, session.credential);
    } on TixException {
      // Best effort: offline, the lists report the failure themselves.
      return;
    }
    if (!ref.mounted) return;
    final repo = ref.read(instancesRepositoryProvider);
    final current = repo.connection(session.connection.id);
    if (current == null) return;
    final updated = _withIdentity(current, me);
    if (updated == current) return;
    await repo.update(updated);
    if (repo.active()?.connectionId == updated.id) {
      await repo.activate(updated.ref);
    }
    if (ref.mounted && state.value?.connection.id == updated.id) {
      state = AsyncData(state.value!.withConnection(updated));
    }
  }

  /// [c] as [me] describes it, each tenant wearing its icon.
  static Connection _withIdentity(Connection c, Actor me) => c.copyWith(
    handle: me.handle.isEmpty ? c.handle : me.handle,
    tenantKey: me.tenantKey.isEmpty ? c.tenantKey : me.tenantKey,
    tenantName: me.tenantName.isEmpty ? c.tenantName : me.tenantName,
    tenantIcon: TenantIcon.ofActor(me),
    memberships: me.memberships.isEmpty
        ? c.memberships
        : [for (final m in me.memberships) Membership.fromAccount(m)],
  );

  /// Records that tenant [tenantKey] now wears [icon] on the active
  /// connection, so the switcher shows it before the next `whoami`.
  Future<void> noteTenantIcon(String tenantKey, TenantIcon icon) async {
    final session = state.value;
    if (session == null) return;
    final repo = ref.read(instancesRepositoryProvider);
    final current = repo.connection(session.connection.id);
    if (current == null) return;
    final updated = current.copyWith(
      tenantIcon: current.tenantKey == tenantKey ? icon : current.tenantIcon,
      memberships: [
        for (final m in current.memberships)
          if (m.tenantKey == tenantKey) m.copyWith(icon: icon) else m,
      ],
    );
    if (updated == current) return;
    await repo.update(updated);
    if (ref.mounted && state.value?.connection.id == updated.id) {
      state = AsyncData(state.value!.withConnection(updated));
    }
  }

  /// Checks that [url] is a tix server that accepts [token], then saves a
  /// token connection on its instance and makes it active. The token is
  /// sent without a tenant, so it lands in its own. With [instanceId] the
  /// connection is added to that saved instance; [replacing] keeps an
  /// existing connection's id, cache and outbox and clears its refusal,
  /// unless the token is in another tenant, which adds a connection.
  /// Throws a [TixException] otherwise.
  Future<void> connect({
    required String url,
    required String token,
    String name = '',
    String? instanceId,
    String? replacing,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final auth = ref.read(authRepositoryProvider);
    final old = replacing == null ? null : repo.connection(replacing);
    final existing = repo.instance(old?.instanceId ?? instanceId ?? '');
    final address = existing?.baseUrl ?? normalizeServerUrl(url);
    if (address == null) throw const TixException(TixErrorKind.badUrl);
    final secret = token.trim();
    if (secret.isEmpty) throw const TixException(TixErrorKind.tokenRequired);
    final baseUrl = await auth.checkServer(address);
    final me = await auth.whoami(baseUrl, BearerCredential(secret));
    final instance = existing ?? _remoteInstance(baseUrl, name);
    final kept = old != null && _sameTenant(old.tenantKey, me.tenantKey)
        ? old
        : null;
    final saved = await repo.save(
      instance: instance,
      connection: _withIdentity(
        kept?.copyWith(kind: ConnectionKind.token, pinned: true) ??
            Connection(
              id: InstancesRepository.newId(),
              instanceId: instance.id,
              kind: ConnectionKind.token,
              label: name.trim(),
              createdAt: DateTime.now(),
            ),
        me,
      ),
      secret: secret,
    );
    await _replaced(kept, saved);
    await _activate(saved.ref);
  }

  /// Whether a connection in [had] may take a credential in [got]: the same
  /// tenant, or one not known on either side.
  static bool _sameTenant(String had, String got) =>
      had.isEmpty || got.isEmpty || had == got;

  /// Settles [old] once [saved] took its place: a secret stored under the
  /// old kind is deleted and the account notification goes.
  Future<void> _replaced(Connection? old, Connection saved) async {
    if (old == null) return;
    if (old.kind != saved.kind) {
      await ref.read(instancesRepositoryProvider).deleteSecret(old);
    }
    unawaited(ref.read(localNotesProvider).cancel(signedOutNoteId));
  }

  /// Saves a sign-in to [baseUrl] holding [session] for [me], and makes it
  /// active. [replacing] keeps an existing connection's id.
  Future<void> saveSignIn({
    required String baseUrl,
    required String email,
    required String session,
    required Actor me,
    required bool pinned,
    String name = '',
    String? replacing,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final old = replacing == null ? null : repo.connection(replacing);
    final instance =
        (old == null ? null : repo.instance(old.instanceId)) ??
        _remoteInstance(baseUrl, name);
    final base =
        old ??
        Connection(
          id: InstancesRepository.newId(),
          instanceId: instance.id,
          kind: ConnectionKind.signIn,
          label: name.trim(),
          createdAt: DateTime.now(),
        );
    final saved = await repo.save(
      instance: instance,
      connection: _withIdentity(
        base.copyWith(
          kind: ConnectionKind.signIn,
          email: email.trim(),
          pinned: pinned,
        ),
        me,
      ),
      secret: session,
    );
    await _replaced(old, saved);
    await _activate(saved.ref);
  }

  /// Saves a token minted by the engine [handle] for [tenant] of the local
  /// database at [dbPath], used [inPlace] through [bookmark] or not, and
  /// makes it active.
  Future<void> saveLocal({
    required String dbPath,
    required LocalHandle handle,
    required TenantRef tenant,
    required String token,
    String name = '',
    bool inPlace = false,
    String bookmark = '',
    SyncFindings found = SyncFindings.none,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final existing = repo.localAt(dbPath);
    final instance = existing == null
        ? Instance(
            id: InstancesRepository.newId(),
            name: name.trim().isEmpty ? _fileName(dbPath) : name.trim(),
            kind: InstanceKind.local,
            dbPath: dbPath,
            inPlace: inPlace,
            bookmark: bookmark,
            createdAt: DateTime.now(),
          )
        : bookmark.isEmpty
        ? existing
        : existing.copyWith(bookmark: bookmark);
    ref.read(localEnginesProvider).adopt(instance, handle, found: found);
    final saved = await repo.save(
      instance: instance,
      connection: Connection(
        id: InstancesRepository.newId(),
        instanceId: instance.id,
        kind: ConnectionKind.token,
        tenantKey: tenant.key,
        tenantName: tenant.name,
        createdAt: DateTime.now(),
      ),
      secret: token,
    );
    await _activate(saved.ref);
  }

  /// Makes [target] the active context. A switchable sign-in moving to
  /// another tenant switches its session first, sending [code] when the
  /// target asks for one; without it a code challenge throws
  /// [TixErrorKind.codeRequired].
  ///
  /// Moving to another context clears the old one's screens and lands on
  /// [landing], a location in the new context, or else on the root of the
  /// tab that was showing. Activating the active context again moves
  /// nothing.
  Future<void> activate(
    ContextRef target, {
    String? code,
    String? landing,
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final connection = repo.connection(target.connectionId);
    if (connection == null) return;
    if (!connection.switchable ||
        target.tenantKey.isEmpty ||
        target.tenantKey == connection.tenantKey) {
      await _move(connection.ref, landing);
      return;
    }
    final instance = repo.instance(connection.instanceId)!;
    final secret = await repo.secret(connection) ?? '';
    final auth = ref.read(authRepositoryProvider);
    final result = await auth.switchTenant(
      instance.baseUrl,
      session: secret,
      tenant: target.tenantKey,
      code: code,
    );
    final session = result.session;
    if (session == null) throw const TixException(TixErrorKind.codeRequired);
    await repo.writeSecret(connection, session.token);
    final me = await auth.whoami(
      instance.baseUrl,
      SessionCredential(session.token),
    );
    final updated = _withIdentity(connection, me);
    await repo.update(updated);
    await _move(updated.ref, landing);
  }

  /// Activates [target], first clearing the screens of the active context
  /// when [target] is another one, then landing on [landing].
  Future<void> _move(ContextRef target, String? landing) async {
    final current = state.value?.ref;
    if (current == null || _sameContext(current, target)) {
      await _activate(target);
      return;
    }
    final moves = ref.read(contextMovesProvider);
    try {
      await moves.leave?.call();
      await _activate(target);
    } finally {
      moves.land?.call(landing);
    }
  }

  /// Pins the sign-in [connectionId] to its tenant, or makes it switchable.
  Future<void> setPinned(String connectionId, {required bool pinned}) async {
    final repo = ref.read(instancesRepositoryProvider);
    final connection = repo.connection(connectionId);
    if (connection == null || connection.kind != ConnectionKind.signIn) return;
    await repo.update(connection.copyWith(pinned: pinned));
    ref.invalidateSelf();
    await future;
  }

  /// Renames the instance [id] to [name] on this device. The session stays
  /// as it is, wearing the new name. Throws [ArgumentError] for a name the
  /// repository refuses.
  Future<void> renameInstance(String id, String name) async {
    final renamed = await ref
        .read(instancesRepositoryProvider)
        .renameInstance(id, name);
    if (renamed == null || !ref.mounted) return;
    final current = state.value;
    if (current != null && current.instance.id == id) {
      state = AsyncData(current.withInstance(renamed));
    }
    _renamed();
  }

  /// Sets the label of the connection [id] on this device; empty reads as
  /// its handle or email. The session stays as it is.
  Future<void> relabelConnection(String id, String label) async {
    final relabelled = await ref
        .read(instancesRepositoryProvider)
        .relabelConnection(id, label);
    if (relabelled == null || !ref.mounted) return;
    final current = state.value;
    if (current != null && current.connection.id == id) {
      state = AsyncData(current.withConnection(relabelled));
    }
    _renamed();
  }

  void _renamed() {
    ref
      ..read(savedContextsEditedProvider.notifier).touch()
      ..read(widgetsStaleProvider.notifier).touch();
  }

  /// Swaps the API token of the remote connection [connectionId] for a
  /// rotated one and keeps only the new value; the old one keeps working for
  /// [grace]. Throws when secure storage
  /// refuses a write or the server refuses; the old token then stays.
  ///
  /// Returns null once the new token is stored. If storing fails after the
  /// server rotated, returns the new token instead, the only copy there is:
  /// the caller shows it once and never logs it. The active session uses it
  /// until the app closes.
  Future<String?> rotateToken(
    String connectionId, {
    String grace = '1m',
  }) async {
    final repo = ref.read(instancesRepositoryProvider);
    final connection = repo.connection(connectionId);
    final instance = repo.instance(connection?.instanceId ?? '');
    if (connection == null ||
        instance == null ||
        connection.kind != ConnectionKind.token ||
        instance.kind != InstanceKind.remote) {
      return null;
    }
    final secret = await repo.secret(connection);
    if (secret == null || secret.isEmpty) {
      throw const TixException(TixErrorKind.tokenRequired);
    }
    await repo.checkSecretsWritable(connection);
    final issued = await ref
        .read(authRepositoryProvider)
        .rotateToken(instance.baseUrl, BearerCredential(secret), grace: grace);
    final active = state.value;
    try {
      await repo.writeSecret(connection, issued.token);
    } on Exception {
      if (active != null && active.connection.id == connectionId) {
        state = AsyncData(
          active.withCredential(BearerCredential(issued.token)),
        );
      }
      return issued.token;
    }
    if (active?.connection.id == connectionId) {
      ref.invalidateSelf();
      await future;
    }
    return null;
  }

  /// Forgets the active connection, falling back to another saved context
  /// if there is one.
  Future<void> signOut() async {
    final current = state.value;
    if (current == null) return;
    await removeConnection(current.connection.id);
  }

  /// Forgets the connection [id] and its secret, ending a sign-in's session.
  Future<void> removeConnection(String id) async {
    final repo = ref.read(instancesRepositoryProvider);
    final connection = repo.connection(id);
    if (connection == null) return;
    _leaving.add(id);
    await ref.read(connectionJobsProvider).stop(id);
    await _endSession(connection);
    await _forgetCache(id);
    final instanceId = connection.instanceId;
    await repo.removeConnection(id);
    if (repo.instance(instanceId) == null) {
      await ref.read(localEnginesProvider).stop(instanceId);
    }
    ref.invalidateSelf();
    await future;
  }

  /// Forgets the instance [id] with all its connections.
  Future<void> removeInstance(String id) async {
    final repo = ref.read(instancesRepositoryProvider);
    for (final c in repo.connectionsOf(id)) {
      _leaving.add(c.id);
      await ref.read(connectionJobsProvider).stop(c.id);
      await _endSession(c);
      await _forgetCache(c.id);
    }
    await ref.read(localEnginesProvider).stop(id);
    await repo.removeInstance(id);
    ref.invalidateSelf();
    await future;
  }

  /// Hands a copy of the local instance [id]'s database to the person. Its
  /// engine stops first, so the copy holds every write, and starts again
  /// afterwards if it was running. Whether the copy went anywhere.
  Future<bool> exportLocal(String id, {Rect? origin}) async {
    final instance = ref.read(instancesRepositoryProvider).instance(id);
    if (instance == null || instance.kind != InstanceKind.local) return false;
    final engines = ref.read(localEnginesProvider);
    final running = engines.running.contains(id);
    await engines.stop(id);
    try {
      return await ref
          .read(filePickingProvider)
          .exportDatabase(instance.dbPath, origin: origin);
    } finally {
      if (running) {
        ref.invalidateSelf();
        await future;
      }
    }
  }

  Future<void> _endSession(Connection connection) async {
    if (connection.kind != ConnectionKind.signIn) return;
    final repo = ref.read(instancesRepositoryProvider);
    final instance = repo.instance(connection.instanceId);
    final secret = await repo.secret(connection);
    if (instance == null || secret == null) return;
    try {
      await ref.read(authRepositoryProvider).logout(instance.baseUrl, secret);
    } on TixException {
      // Forgetting must not depend on the server: an expired session or an
      // unreachable host still lets the person remove the connection.
    }
  }

  /// Drops what was cached for [connectionId]: a forgotten connection
  /// leaves no copy of its server's data behind.
  Future<void> _forgetCache(String connectionId) async {
    await ref.read(syncStoresProvider).forget(connectionId);
    try {
      await ref.read(cacheStoreProvider).clearConnection(connectionId);
    } on Exception catch (e, s) {
      log(
        'could not clear the cache of $connectionId',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> _activate(ContextRef ref) async {
    await this.ref.read(instancesRepositoryProvider).activate(ref);
    this.ref.invalidateSelf();
    await future;
  }

  /// Whether [a] and [b] are one context: a tenant not known yet on either
  /// side is the connection's only one.
  static bool _sameContext(ContextRef a, ContextRef b) =>
      a.connectionId == b.connectionId &&
      (a.tenantKey.isEmpty ||
          b.tenantKey.isEmpty ||
          a.tenantKey == b.tenantKey);

  Instance _remoteInstance(String baseUrl, String name) =>
      ref.read(instancesRepositoryProvider).remoteAt(baseUrl) ??
      Instance(
        id: InstancesRepository.newId(),
        name: name.trim().isEmpty ? Uri.parse(baseUrl).host : name.trim(),
        kind: InstanceKind.remote,
        baseUrl: baseUrl,
        createdAt: DateTime.now(),
      );

  static String _fileName(String path) {
    final name = path.split(RegExp(r'[/\\]')).last;
    return name.endsWith('.db') ? name.substring(0, name.length - 3) : name;
  }
}

/// The router's part in moving to another context. Without a router a
/// move only changes the session.
class ContextMoves {
  /// Takes down the screens of the context being left, before the session
  /// changes, so none of them asks the new context for what it showed.
  Future<void> Function()? leave;

  /// Opens a location in the new context once it is active, or the root of
  /// the tab that was showing when given null.
  void Function(String? landing)? land;
}

/// The hooks a move to another context calls; the router sets them.
@Riverpod(keepAlive: true)
ContextMoves contextMoves(Ref ref) => ContextMoves();

/// One place the switcher can go: a connection in one tenant.
@immutable
class ContextEntry {
  /// Creates an entry.
  const ContextEntry({
    required this.instance,
    required this.connection,
    required this.tenantKey,
    required this.tenantName,
    this.icon = const TenantIcon(),
    this.elsewhere = '',
  });

  /// The instance.
  final Instance instance;

  /// The connection.
  final Connection connection;

  /// The tenant.
  final String tenantKey;

  /// The tenant's name, its key when unknown.
  final String tenantName;

  /// The tenant's icon; none draws the monogram of its name.
  final TenantIcon icon;

  /// The tenant's own address when it is served there and not here.
  final String elsewhere;

  /// The context this entry opens.
  ContextRef get ref =>
      ContextRef(connectionId: connection.id, tenantKey: tenantKey);
}

/// An instance with its connections and the contexts they reach.
@immutable
class InstanceGroup {
  /// Creates a group.
  const InstanceGroup({
    required this.instance,
    required this.connections,
    required this.entries,
  });

  /// The instance.
  final Instance instance;

  /// Its connections.
  final List<Connection> connections;

  /// The contexts its connections reach.
  final List<ContextEntry> entries;
}

/// Everything the switcher and the instances screen draw.
@immutable
class ContextDirectory {
  /// Creates a directory.
  const ContextDirectory({required this.recent, required this.groups});

  /// Recent contexts, newest first.
  final List<ContextEntry> recent;

  /// Every instance, in the order they were added.
  final List<InstanceGroup> groups;
}

/// The contexts each connection reaches: one for a pinned connection, one
/// per membership for a switchable one.
List<ContextEntry> entriesOf(Instance instance, Connection connection) {
  if (!connection.switchable || connection.memberships.isEmpty) {
    return [
      ContextEntry(
        instance: instance,
        connection: connection,
        tenantKey: connection.tenantKey,
        tenantName: connection.tenantLabel,
        icon: connection.tenantIcon,
      ),
    ];
  }
  return [
    for (final Membership m in connection.memberships)
      ContextEntry(
        instance: instance,
        connection: connection,
        tenantKey: m.tenantKey,
        tenantName: m.tenantName.isEmpty ? m.tenantKey : m.tenantName,
        icon: m.icon,
        elsewhere: m.servedElsewhere(instance.host) ? m.host : '',
      ),
  ];
}

/// Ticks when a saved instance or connection changed without the session
/// changing, such as a rename, so the directory is read again.
@Riverpod(keepAlive: true)
class SavedContextsEdited extends _$SavedContextsEdited {
  @override
  int build() => 0;

  /// Says the saved contexts changed.
  void touch() => state++;
}

/// The saved contexts, refreshed whenever the session changes or one is
/// edited.
@riverpod
ContextDirectory contextDirectory(Ref ref) {
  ref
    ..watch(sessionControllerProvider)
    ..watch(savedContextsEditedProvider);
  final repo = ref.watch(instancesRepositoryProvider);
  final connections = repo.connections();
  final groups = [
    for (final i in repo.instances())
      () {
        final own = [
          for (final c in connections)
            if (c.instanceId == i.id) c,
        ];
        return InstanceGroup(
          instance: i,
          connections: own,
          entries: [for (final c in own) ...entriesOf(i, c)],
        );
      }(),
  ];
  final all = [for (final g in groups) ...g.entries];
  final recent = <ContextEntry>[];
  for (final r in repo.recents()) {
    for (final e in all) {
      final same =
          e.connection.id == r.connectionId &&
          (!e.connection.switchable || e.tenantKey == r.tenantKey);
      if (same && !recent.contains(e) && e.elsewhere.isEmpty) recent.add(e);
    }
  }
  return ContextDirectory(recent: recent, groups: groups);
}

/// The API client for the active session.
///
/// A local instance's client wakes its engine before every request, so an
/// engine stopped while idle comes back on its own. Kept alive so live
/// updates, which outlive every screen, share it.
@Riverpod(keepAlive: true)
TixApi sessionApi(Ref ref) {
  final target = ref.watch(
    sessionControllerProvider.select(
      (s) => (
        s.value?.baseUrl,
        s.value?.credential,
        s.value?.problem,
        s.value?.instance.kind == InstanceKind.local,
      ),
    ),
  );
  final (baseUrl, credential, problem, local) = target;
  if (problem != null) throw problem;
  if (baseUrl == null) throw StateError('no active session');
  final api = ref.watch(tixApiFactoryProvider)(baseUrl, credential);
  final instance = ref.read(sessionControllerProvider).value?.instance;
  if (local && instance != null) {
    final engines = ref.watch(localEnginesProvider);
    api.transport.dio.interceptors.insert(
      0,
      LocalWakeInterceptor(
        wake: ({required background}) async {
          final (h, held) = await engines.attend(
            instance,
            background: background,
          );
          return (h.baseUrl, held);
        },
        done: () => engines.done(instance.id),
      ),
    );
  }
  return api;
}

/// The background work running per connection, stopped before a forgotten
/// connection's files are deleted.
@Riverpod(keepAlive: true)
ConnectionJobs connectionJobs(Ref ref) => ConnectionJobs();

/// The cache scope of the active context, null with no session.
///
/// A connection reaches one tenant unless it is a switchable sign-in, so
/// only that kind names its tenant in the scope. The rest leave it empty,
/// which keeps the scope stable while a background `whoami` fills in the
/// tenant's key.
@Riverpod(keepAlive: true)
CacheScope? activeCacheScope(Ref ref) => ref.watch(
  sessionControllerProvider.select((s) {
    final c = s.value?.connection;
    if (c == null) return null;
    return CacheScope(c.id, c.switchable ? c.tenantKey : '');
  }),
);

/// The response cache of the active context. Reads are best effort, so a
/// cache that cannot be opened behaves as an empty one.
@riverpod
ResponseCache responseCache(Ref ref) {
  final scope = ref.watch(activeCacheScopeProvider);
  if (scope == null) throw StateError('no active session');
  final cache = ResponseCache(
    ref.watch(cacheStoreProvider),
    scope,
    now: ref.watch(clockProvider),
  );
  ref.onDispose(cache.dispose);
  return cache;
}

/// The outbox, conflicts and drafts of the active context, kept beside its
/// cache under `sync/`.
@Riverpod(keepAlive: true)
SyncStore syncStore(Ref ref) {
  final scope = ref.watch(activeCacheScopeProvider);
  if (scope == null) throw StateError('no active session');
  return ref.watch(syncStoresProvider).of(scope);
}

/// Every context's [SyncStore], kept for the life of the app so a context
/// left and come back to finds the same one.
@Riverpod(keepAlive: true)
SyncStores syncStores(Ref ref) {
  final ownership = ref.watch(outboxOwnershipProvider);
  return SyncStores(
    ref.watch(cacheStoreProvider),
    now: ref.watch(clockProvider),
    owned: ownership.isOwned ? null : ownership.owned,
  );
}

/// Whether the active context's server is known to be out of reach, so
/// writes go straight to the outbox instead of waiting for a timeout. The
/// outbox replay (`core/offline/outbox.dart`) keeps it current.
@Riverpod(keepAlive: true)
class ServerOffline extends _$ServerOffline {
  @override
  bool build() => false;

  /// Records whether the server is out of reach.
  void set({required bool offline}) {
    if (state != offline) state = offline;
  }
}

/// Writes made while the server cannot be reached, for the active context.
@Riverpod(keepAlive: true)
Outbox outbox(Ref ref) => Outbox(
  ref.watch(syncStoreProvider),
  offline: () => ref.mounted && ref.read(serverOfflineProvider),
  clock: ref.watch(clockProvider),
);

/// Projects and tasks for the active session.
@riverpod
TasksRepository tasksRepository(Ref ref) => TasksRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
  outbox: ref.watch(outboxProvider),
  eviction: ref.watch(projectEvictionProvider),
);

/// Drops what the active context saved about projects the reader may no
/// longer see, with them the offline selection.
@riverpod
ProjectEviction projectEviction(Ref ref) {
  final scope = ref.watch(activeCacheScopeProvider);
  final prefs = ref.watch(offlinePrefsRepositoryProvider);
  return ProjectEviction(
    ref.watch(responseCacheProvider),
    onForget: scope == null ? null : (keys) => prefs.dropProjects(scope, keys),
  );
}

/// What the task screen reads and changes, for the active session.
@riverpod
TaskDetailRepository taskDetailRepository(Ref ref) => TaskDetailRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
  outbox: ref.watch(outboxProvider),
);

/// Listings, quick and bulk actions and workflows for the active session.
@riverpod
TaskListRepository taskListRepository(Ref ref) => TaskListRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
  outbox: ref.watch(outboxProvider),
  eviction: ref.watch(projectEvictionProvider),
);

/// View arrangements and saved filters for the active session.
@riverpod
ViewPrefsRepository viewPrefsRepository(Ref ref) => ViewPrefsRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
);

/// Counts resets of the reader's view arrangements made away from the views,
/// such as from Settings. Views watch it, so an open board or My work reads
/// its arrangement again without either feature importing the other.
@Riverpod(keepAlive: true)
class ArrangementResets extends _$ArrangementResets {
  @override
  int build() => 0;

  /// Says the arrangements changed on the server.
  void bump() => state++;
}

/// The inbox, personal channels and the summary for the active session.
@riverpod
InboxRepository inboxRepository(Ref ref) => InboxRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
);

/// Who the active credential is, for the active session.
@riverpod
IdentityRepository identityRepository(Ref ref) => IdentityRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
);

/// Project administration, custom fields and the reader's project stars,
/// for the active session.
@riverpod
ProjectsRepository projectsRepository(Ref ref) => ProjectsRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
  outbox: ref.watch(outboxProvider),
  eviction: ref.watch(projectEvictionProvider),
);

/// The tenant's workflows, for the active session.
@riverpod
WorkflowsRepository workflowsRepository(Ref ref) => WorkflowsRepository(
  ref.watch(sessionApiProvider),
  ref.watch(responseCacheProvider),
);
