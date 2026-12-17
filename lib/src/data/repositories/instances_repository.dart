// SPDX-License-Identifier: AGPL-3.0-or-later

import 'dart:convert';

import 'package:tix_mobile/src/core/config/server_url.dart';
import 'package:tix_mobile/src/core/storage/stores.dart';
import 'package:tix_mobile/src/data/models/connection.dart';
import 'package:tix_mobile/src/data/models/instance.dart';
import 'package:tix_mobile/src/data/models/server_context.dart';

/// What the 0.1 saved servers become.
typedef Migrated = ({
  List<Instance> instances,
  List<Connection> connections,
  ContextRef? active,
});

/// Turns the 0.1 `contexts` list and active id into instances and token
/// connections. Each connection keeps its context's id, so its token stays
/// under the same secure storage key.
Migrated migrateServers(String? contextsJson, String? activeId, DateTime now) {
  if (contextsJson == null) {
    return (instances: const [], connections: const [], active: null);
  }
  final old = [
    for (final e in jsonDecode(contextsJson) as List<dynamic>)
      ServerContext.fromJson(e as Map<String, dynamic>),
  ];
  final byUrl = <String, Instance>{};
  final connections = <Connection>[];
  for (final c in old) {
    final instance = byUrl.putIfAbsent(
      c.baseUrl,
      () => Instance(
        id: 'i-${c.id}',
        name: c.name,
        kind: InstanceKind.remote,
        baseUrl: c.baseUrl,
        createdAt: now,
      ),
    );
    connections.add(
      Connection(
        id: c.id,
        instanceId: instance.id,
        kind: ConnectionKind.token,
        label: c.name,
        handle: c.handle,
        createdAt: now,
      ),
    );
  }
  final active = connections.any((c) => c.id == activeId)
      ? ContextRef(connectionId: activeId!)
      : null;
  return (
    instances: byUrl.values.toList(),
    connections: connections,
    active: active,
  );
}

/// Instances and connections in settings, their secrets in secure storage.
class InstancesRepository {
  /// Keeps lists in [_settings] and secrets in [_secrets].
  InstancesRepository(this._settings, this._secrets, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  static const _instancesKey = 'instances';
  static const _connectionsKey = 'connections';
  static const _activeKey = 'context.active';
  static const _recentKey = 'context.recent';
  static const _versionKey = 'storage.version';
  static const _legacyListKey = 'contexts';
  static const _legacyActiveKey = 'contexts.active';

  /// How many recent contexts are remembered.
  static const recentLimit = 8;

  final KeyValueStore _settings;
  final SecretStore _secrets;
  final DateTime Function() _now;
  bool _sessionsChecked = false;
  static int _counter = 0;

  /// A new identifier, unique on this device.
  static String newId() =>
      '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}'
      '${(_counter++).toRadixString(36)}';

  /// Moves 0.1's saved servers over, once, then tidies saved addresses and,
  /// once per run, marks sign-ins that lost their session. The old keys are
  /// left in place so an older build still opens.
  Future<void> migrate() async {
    if (_settings.read(_versionKey) == null) await _migrateLegacy();
    await tidyAddresses();
    if (_sessionsChecked) return;
    _sessionsChecked = true;
    await markSignedOut();
  }

  /// Marks refused every remote sign-in that holds no session, so it reads
  /// like one the server refused: 0.22.0 deleted a refused session without
  /// marking the connection, and a restored device can lose its keychain.
  /// A session secure storage cannot read now is left alone.
  Future<void> markSignedOut() async {
    for (final c in connections()) {
      if (c.kind != ConnectionKind.signIn || c.refused) continue;
      if (instance(c.instanceId)?.kind != InstanceKind.remote) continue;
      final String? session;
      try {
        session = await secret(c);
      } on Exception {
        continue;
      }
      if (session == null || session.isEmpty) {
        await update(c.copyWith(refusedAt: _now()));
      }
    }
  }

  Future<void> _migrateLegacy() async {
    if (_settings.read(_instancesKey) == null) {
      final m = migrateServers(
        _settings.read(_legacyListKey),
        _settings.read(_legacyActiveKey),
        _now(),
      );
      await _writeInstances(m.instances);
      await _writeConnections(m.connections);
      final active = m.active;
      if (active != null) {
        await _settings.write(_activeKey, jsonEncode(active.toJson()));
        await _writeRecents([active]);
      }
    }
    await _settings.write(_versionKey, '2');
  }

  /// Every instance, in the order they were added.
  List<Instance> instances() => [
    for (final e in _readList(_instancesKey))
      Instance.fromJson(e as Map<String, dynamic>),
  ];

  /// Every connection, in the order they were added.
  List<Connection> connections() => [
    for (final e in _readList(_connectionsKey))
      Connection.fromJson(e as Map<String, dynamic>),
  ];

  /// The connections of the instance [instanceId].
  List<Connection> connectionsOf(String instanceId) => [
    for (final c in connections())
      if (c.instanceId == instanceId) c,
  ];

  /// The instance [id], null when there is none.
  Instance? instance(String id) => _find(instances(), (i) => i.id == id);

  /// The connection [id], null when there is none.
  Connection? connection(String id) => _find(connections(), (c) => c.id == id);

  /// The remote instance at [baseUrl], however it is spelled, null when none
  /// is saved.
  Instance? remoteAt(String baseUrl) {
    final want = _address(baseUrl);
    return _find(
      instances(),
      (i) => i.kind == InstanceKind.remote && _address(i.baseUrl) == want,
    );
  }

  /// Rewrites each remote instance's address as [normalizeServerUrl] spells
  /// it, and folds instances that then share an address into the first,
  /// moving their connections to it. Secrets are keyed by connection, so
  /// none moves.
  Future<void> tidyAddresses() async {
    final kept = <String, String>{};
    final folded = <String, String>{};
    final tidy = <Instance>[];
    var changed = false;
    for (final i in instances()) {
      if (i.kind != InstanceKind.remote) {
        tidy.add(i);
        continue;
      }
      final url = _address(i.baseUrl);
      final first = kept[url];
      if (first != null) {
        folded[i.id] = first;
        changed = true;
        continue;
      }
      kept[url] = i.id;
      tidy.add(url == i.baseUrl ? i : i.copyWith(baseUrl: url));
      changed |= url != i.baseUrl;
    }
    if (!changed) return;
    await _writeConnections([
      for (final c in connections())
        c.copyWith(instanceId: folded[c.instanceId] ?? c.instanceId),
    ]);
    await _writeInstances(tidy);
  }

  static String _address(String url) => normalizeServerUrl(url) ?? url;

  /// The local instance on [dbPath], null when none is saved.
  Instance? localAt(String dbPath) => _find(
    instances(),
    (i) => i.kind == InstanceKind.local && i.dbPath == dbPath,
  );

  /// The active context, null when none is saved or it no longer exists.
  ContextRef? active() {
    final raw = _settings.read(_activeKey);
    if (raw == null) return null;
    final ref = ContextRef.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    return connection(ref.connectionId) == null ? null : ref;
  }

  /// Recent contexts, newest first, of connections that still exist.
  List<ContextRef> recents() {
    final ids = {for (final c in connections()) c.id};
    return [
      for (final e in _readList(_recentKey))
        if (ids.contains((e as Map<String, dynamic>)['connection_id']))
          ContextRef.fromJson(e),
    ];
  }

  /// The secret of [connection]: its API token or its session.
  Future<String?> secret(Connection connection) =>
      _secrets.read(_secretKey(connection));

  /// Replaces the secret of [connection].
  Future<void> writeSecret(Connection connection, String secret) =>
      _secrets.write(_secretKey(connection), secret);

  /// Forgets the secret of [connection], keeping the connection itself.
  Future<void> deleteSecret(Connection connection) =>
      _secrets.delete(_secretKey(connection));

  /// Throws when secure storage would refuse to replace the secret of
  /// [connection] now, such as a locked keyring, by writing and removing a
  /// throwaway value next to it.
  Future<void> checkSecretsWritable(Connection connection) async {
    final key = 'probe.${connection.id}';
    await _secrets.write(key, 'probe');
    await _secrets.delete(key);
  }

  /// Saves [connection] on [instance] with [secret], replacing a connection
  /// of the same kind, handle, email and tenant there, and returns what was
  /// saved. A tenant not known matches none, so two tenants never fold into
  /// one connection. The instance is added or updated too. A connection
  /// saved with a new secret is no longer refused.
  Future<Connection> save({
    required Instance instance,
    required Connection connection,
    required String secret,
  }) async {
    final same = _find(
      connections(),
      (c) =>
          c.id != connection.id &&
          c.instanceId == instance.id &&
          c.kind == connection.kind &&
          c.handle == connection.handle &&
          c.email == connection.email &&
          c.tenantKey.isNotEmpty &&
          c.tenantKey == connection.tenantKey,
    );
    final saved = same == null
        ? connection.copyWith(instanceId: instance.id, refusedAt: null)
        : connection.copyWith(
            id: same.id,
            instanceId: instance.id,
            createdAt: same.createdAt,
            refusedAt: null,
          );
    await writeSecret(saved, secret);
    await _upsertInstance(instance);
    await _upsertConnection(saved);
    return saved;
  }

  /// Reads the saved lists again, for what another isolate, such as the
  /// widgets' headless run, wrote since.
  Future<void> reload() => _settings.reload();

  /// Replaces the stored record of [connection], keeping its secret and a
  /// refusal recorded since it was read: only [save] clears one.
  Future<void> update(Connection connection) async {
    await reload();
    final refusedAt =
        connection.refusedAt ?? this.connection(connection.id)?.refusedAt;
    await _upsertConnection(connection.copyWith(refusedAt: refusedAt));
  }

  /// Replaces the stored record of [instance], when it is still saved.
  Future<void> updateInstance(Instance instance) async {
    if (this.instance(instance.id) == null) return;
    await _upsertInstance(instance);
  }

  /// Renames the instance [id] to [name], trimmed, and returns it; null when
  /// it is no longer saved. Throws [ArgumentError] when the name is empty or
  /// longer than [InstanceNames.maxLength]. Names need not be unique.
  Future<Instance?> renameInstance(String id, String name) async {
    final tidy = InstanceNames.tidy(name);
    if (tidy.isEmpty || InstanceNames.tooLong(tidy)) {
      throw ArgumentError.value(name, 'name');
    }
    await reload();
    final found = instance(id);
    if (found == null) return null;
    final renamed = found.copyWith(name: tidy);
    await _upsertInstance(renamed);
    return renamed;
  }

  /// Sets the label of the connection [id] to [label], trimmed, and returns
  /// it; null when it is no longer saved. An empty label is stored, and the
  /// connection then reads as its handle or email. Throws [ArgumentError]
  /// when the label is longer than [InstanceNames.maxLength].
  Future<Connection?> relabelConnection(String id, String label) async {
    final tidy = InstanceNames.tidy(label);
    if (InstanceNames.tooLong(tidy)) throw ArgumentError.value(label, 'label');
    await reload();
    final found = connection(id);
    if (found == null) return null;
    final relabelled = found.copyWith(label: tidy);
    await _upsertConnection(relabelled);
    return relabelled;
  }

  /// Makes [ref] the active context and the most recent one.
  Future<void> activate(ContextRef ref) async {
    await reload();
    final now = _now();
    final conn = connection(ref.connectionId);
    if (conn == null) return;
    await _settings.write(_activeKey, jsonEncode(ref.toJson()));
    await _writeRecents([
      ref,
      for (final r in recents())
        if (r != ref) r,
    ]);
    await _upsertConnection(conn.copyWith(lastUsedAt: now));
    final instance = this.instance(conn.instanceId);
    if (instance != null) {
      await _upsertInstance(instance.copyWith(lastUsedAt: now));
    }
  }

  /// Forgets the connection [id] and its secret, and its instance when that
  /// was the last connection. When it was active, the most recent remaining
  /// context, else the first connection, becomes active.
  Future<void> removeConnection(String id) async {
    await reload();
    final conn = connection(id);
    if (conn == null) return;
    await _secrets.delete(_secretKey(conn));
    await _writeConnections([
      for (final c in connections())
        if (c.id != id) c,
    ]);
    if (connectionsOf(conn.instanceId).isEmpty) {
      await _writeInstances([
        for (final i in instances())
          if (i.id != conn.instanceId) i,
      ]);
    }
    await _writeRecents(recents());
    await _settleActive();
  }

  /// Forgets the instance [id] with every connection and secret it holds.
  Future<void> removeInstance(String id) async {
    for (final c in connectionsOf(id)) {
      await removeConnection(c.id);
    }
    await _writeInstances([
      for (final i in instances())
        if (i.id != id) i,
    ]);
  }

  Future<void> _settleActive() async {
    if (active() != null) return;
    final next = recents().firstOrNull;
    final first = connections().firstOrNull;
    if (next != null) {
      await _settings.write(_activeKey, jsonEncode(next.toJson()));
    } else if (first != null) {
      await _settings.write(
        _activeKey,
        jsonEncode(
          ContextRef(
            connectionId: first.id,
            tenantKey: first.tenantKey,
          ).toJson(),
        ),
      );
    } else {
      await _settings.delete(_activeKey);
    }
  }

  static String _secretKey(Connection c) => switch (c.kind) {
    ConnectionKind.token => 'token.${c.id}',
    ConnectionKind.signIn => 'session.${c.id}',
  };

  static T? _find<T>(List<T> list, bool Function(T) test) {
    for (final e in list) {
      if (test(e)) return e;
    }
    return null;
  }

  List<dynamic> _readList(String key) {
    final raw = _settings.read(key);
    return raw == null ? const [] : jsonDecode(raw) as List<dynamic>;
  }

  /// Replaces the stored record of [instance], or adds it.
  Future<void> _upsertInstance(Instance instance) {
    final list = instances();
    final at = list.indexWhere((i) => i.id == instance.id);
    if (at < 0) {
      list.add(instance);
    } else {
      list[at] = instance;
    }
    return _writeInstances(list);
  }

  Future<void> _upsertConnection(Connection connection) async {
    await reload();
    final list = connections();
    final at = list.indexWhere((c) => c.id == connection.id);
    if (at < 0) {
      list.add(connection);
    } else {
      list[at] = connection;
    }
    await _writeConnections(list);
  }

  Future<void> _writeInstances(List<Instance> list) => _settings.write(
    _instancesKey,
    jsonEncode([for (final i in list) i.toJson()]),
  );

  Future<void> _writeConnections(List<Connection> list) => _settings.write(
    _connectionsKey,
    jsonEncode([for (final c in list) c.toJson()]),
  );

  Future<void> _writeRecents(List<ContextRef> list) => _settings.write(
    _recentKey,
    jsonEncode([for (final r in list.take(recentLimit)) r.toJson()]),
  );
}
