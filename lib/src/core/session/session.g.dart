// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'session.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The saved instances and connections.

@ProviderFor(instancesRepository)
final instancesRepositoryProvider = InstancesRepositoryProvider._();

/// The saved instances and connections.

final class InstancesRepositoryProvider
    extends
        $FunctionalProvider<
          InstancesRepository,
          InstancesRepository,
          InstancesRepository
        >
    with $Provider<InstancesRepository> {
  /// The saved instances and connections.
  InstancesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'instancesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$instancesRepositoryHash();

  @$internal
  @override
  $ProviderElement<InstancesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  InstancesRepository create(Ref ref) {
    return instancesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InstancesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InstancesRepository>(value),
    );
  }
}

String _$instancesRepositoryHash() =>
    r'b2d50ab3dc5683629e13e83047ad11d52489fe5a';

/// Server checks, sign-in and tenant switches.

@ProviderFor(authRepository)
final authRepositoryProvider = AuthRepositoryProvider._();

/// Server checks, sign-in and tenant switches.

final class AuthRepositoryProvider
    extends $FunctionalProvider<AuthRepository, AuthRepository, AuthRepository>
    with $Provider<AuthRepository> {
  /// Server checks, sign-in and tenant switches.
  AuthRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'authRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$authRepositoryHash();

  @$internal
  @override
  $ProviderElement<AuthRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AuthRepository create(Ref ref) {
    return authRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuthRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuthRepository>(value),
    );
  }
}

String _$authRepositoryHash() => r'4686c63ff368de2d2809164c53a981223ac96509';

/// Confirms and records refused credentials, for the app and the widgets'
/// headless run alike.

@ProviderFor(refusedCredentials)
final refusedCredentialsProvider = RefusedCredentialsProvider._();

/// Confirms and records refused credentials, for the app and the widgets'
/// headless run alike.

final class RefusedCredentialsProvider
    extends
        $FunctionalProvider<
          RefusedCredentials,
          RefusedCredentials,
          RefusedCredentials
        >
    with $Provider<RefusedCredentials> {
  /// Confirms and records refused credentials, for the app and the widgets'
  /// headless run alike.
  RefusedCredentialsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'refusedCredentialsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$refusedCredentialsHash();

  @$internal
  @override
  $ProviderElement<RefusedCredentials> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  RefusedCredentials create(Ref ref) {
    return refusedCredentials(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RefusedCredentials value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RefusedCredentials>(value),
    );
  }
}

String _$refusedCredentialsHash() =>
    r'eccfab4702861689e76955bc26215fbda277763b';

/// The active session: null until someone connects, and again once the
/// server refuses a sign-in's session.

@ProviderFor(SessionController)
final sessionControllerProvider = SessionControllerProvider._();

/// The active session: null until someone connects, and again once the
/// server refuses a sign-in's session.
final class SessionControllerProvider
    extends $AsyncNotifierProvider<SessionController, Session?> {
  /// The active session: null until someone connects, and again once the
  /// server refuses a sign-in's session.
  SessionControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionControllerHash();

  @$internal
  @override
  SessionController create() => SessionController();
}

String _$sessionControllerHash() => r'dc6af1e9f6656fc86ab3d927e9058e16002e6ee8';

/// The active session: null until someone connects, and again once the
/// server refuses a sign-in's session.

abstract class _$SessionController extends $AsyncNotifier<Session?> {
  FutureOr<Session?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Session?>, Session?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Session?>, Session?>,
              AsyncValue<Session?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The hooks a move to another context calls; the router sets them.

@ProviderFor(contextMoves)
final contextMovesProvider = ContextMovesProvider._();

/// The hooks a move to another context calls; the router sets them.

final class ContextMovesProvider
    extends $FunctionalProvider<ContextMoves, ContextMoves, ContextMoves>
    with $Provider<ContextMoves> {
  /// The hooks a move to another context calls; the router sets them.
  ContextMovesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contextMovesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contextMovesHash();

  @$internal
  @override
  $ProviderElement<ContextMoves> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ContextMoves create(Ref ref) {
    return contextMoves(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContextMoves value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContextMoves>(value),
    );
  }
}

String _$contextMovesHash() => r'9678d5d09fc240daf4eeba7258ffc814abca1c53';

/// Ticks when a saved instance or connection changed without the session
/// changing, such as a rename, so the directory is read again.

@ProviderFor(SavedContextsEdited)
final savedContextsEditedProvider = SavedContextsEditedProvider._();

/// Ticks when a saved instance or connection changed without the session
/// changing, such as a rename, so the directory is read again.
final class SavedContextsEditedProvider
    extends $NotifierProvider<SavedContextsEdited, int> {
  /// Ticks when a saved instance or connection changed without the session
  /// changing, such as a rename, so the directory is read again.
  SavedContextsEditedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedContextsEditedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedContextsEditedHash();

  @$internal
  @override
  SavedContextsEdited create() => SavedContextsEdited();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$savedContextsEditedHash() =>
    r'a731e6c36c8b77f257b323f87ea40704cf98b681';

/// Ticks when a saved instance or connection changed without the session
/// changing, such as a rename, so the directory is read again.

abstract class _$SavedContextsEdited extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The saved contexts, refreshed whenever the session changes or one is
/// edited.

@ProviderFor(contextDirectory)
final contextDirectoryProvider = ContextDirectoryProvider._();

/// The saved contexts, refreshed whenever the session changes or one is
/// edited.

final class ContextDirectoryProvider
    extends
        $FunctionalProvider<
          ContextDirectory,
          ContextDirectory,
          ContextDirectory
        >
    with $Provider<ContextDirectory> {
  /// The saved contexts, refreshed whenever the session changes or one is
  /// edited.
  ContextDirectoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'contextDirectoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$contextDirectoryHash();

  @$internal
  @override
  $ProviderElement<ContextDirectory> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ContextDirectory create(Ref ref) {
    return contextDirectory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ContextDirectory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ContextDirectory>(value),
    );
  }
}

String _$contextDirectoryHash() => r'77e30d34d87ddd39cf331adb5753af043b3dff70';

/// The API client for the active session.
///
/// A local instance's client wakes its engine before every request, so an
/// engine stopped while idle comes back on its own. Kept alive so live
/// updates, which outlive every screen, share it.

@ProviderFor(sessionApi)
final sessionApiProvider = SessionApiProvider._();

/// The API client for the active session.
///
/// A local instance's client wakes its engine before every request, so an
/// engine stopped while idle comes back on its own. Kept alive so live
/// updates, which outlive every screen, share it.

final class SessionApiProvider
    extends $FunctionalProvider<TixApi, TixApi, TixApi>
    with $Provider<TixApi> {
  /// The API client for the active session.
  ///
  /// A local instance's client wakes its engine before every request, so an
  /// engine stopped while idle comes back on its own. Kept alive so live
  /// updates, which outlive every screen, share it.
  SessionApiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionApiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionApiHash();

  @$internal
  @override
  $ProviderElement<TixApi> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TixApi create(Ref ref) {
    return sessionApi(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TixApi value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TixApi>(value),
    );
  }
}

String _$sessionApiHash() => r'3a78e160c1c61bcb720481da3e761644ddb21acf';

/// The background work running per connection, stopped before a forgotten
/// connection's files are deleted.

@ProviderFor(connectionJobs)
final connectionJobsProvider = ConnectionJobsProvider._();

/// The background work running per connection, stopped before a forgotten
/// connection's files are deleted.

final class ConnectionJobsProvider
    extends $FunctionalProvider<ConnectionJobs, ConnectionJobs, ConnectionJobs>
    with $Provider<ConnectionJobs> {
  /// The background work running per connection, stopped before a forgotten
  /// connection's files are deleted.
  ConnectionJobsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectionJobsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectionJobsHash();

  @$internal
  @override
  $ProviderElement<ConnectionJobs> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectionJobs create(Ref ref) {
    return connectionJobs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectionJobs value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectionJobs>(value),
    );
  }
}

String _$connectionJobsHash() => r'6d03adf5a2af6d256ed900a0b7a503b5a17ddedf';

/// The cache scope of the active context, null with no session.
///
/// A connection reaches one tenant unless it is a switchable sign-in, so
/// only that kind names its tenant in the scope. The rest leave it empty,
/// which keeps the scope stable while a background `whoami` fills in the
/// tenant's key.

@ProviderFor(activeCacheScope)
final activeCacheScopeProvider = ActiveCacheScopeProvider._();

/// The cache scope of the active context, null with no session.
///
/// A connection reaches one tenant unless it is a switchable sign-in, so
/// only that kind names its tenant in the scope. The rest leave it empty,
/// which keeps the scope stable while a background `whoami` fills in the
/// tenant's key.

final class ActiveCacheScopeProvider
    extends $FunctionalProvider<CacheScope?, CacheScope?, CacheScope?>
    with $Provider<CacheScope?> {
  /// The cache scope of the active context, null with no session.
  ///
  /// A connection reaches one tenant unless it is a switchable sign-in, so
  /// only that kind names its tenant in the scope. The rest leave it empty,
  /// which keeps the scope stable while a background `whoami` fills in the
  /// tenant's key.
  ActiveCacheScopeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeCacheScopeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeCacheScopeHash();

  @$internal
  @override
  $ProviderElement<CacheScope?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  CacheScope? create(Ref ref) {
    return activeCacheScope(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CacheScope? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CacheScope?>(value),
    );
  }
}

String _$activeCacheScopeHash() => r'c470c85327aa8ff9df5c2559b4d3ee31df840cf8';

/// The response cache of the active context. Reads are best effort, so a
/// cache that cannot be opened behaves as an empty one.

@ProviderFor(responseCache)
final responseCacheProvider = ResponseCacheProvider._();

/// The response cache of the active context. Reads are best effort, so a
/// cache that cannot be opened behaves as an empty one.

final class ResponseCacheProvider
    extends $FunctionalProvider<ResponseCache, ResponseCache, ResponseCache>
    with $Provider<ResponseCache> {
  /// The response cache of the active context. Reads are best effort, so a
  /// cache that cannot be opened behaves as an empty one.
  ResponseCacheProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'responseCacheProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$responseCacheHash();

  @$internal
  @override
  $ProviderElement<ResponseCache> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ResponseCache create(Ref ref) {
    return responseCache(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ResponseCache value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ResponseCache>(value),
    );
  }
}

String _$responseCacheHash() => r'c5f322dab90f541372a7ee09d6d4661419f3131c';

/// The outbox, conflicts and drafts of the active context, kept beside its
/// cache under `sync/`.

@ProviderFor(syncStore)
final syncStoreProvider = SyncStoreProvider._();

/// The outbox, conflicts and drafts of the active context, kept beside its
/// cache under `sync/`.

final class SyncStoreProvider
    extends $FunctionalProvider<SyncStore, SyncStore, SyncStore>
    with $Provider<SyncStore> {
  /// The outbox, conflicts and drafts of the active context, kept beside its
  /// cache under `sync/`.
  SyncStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStoreHash();

  @$internal
  @override
  $ProviderElement<SyncStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncStore create(Ref ref) {
    return syncStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStore>(value),
    );
  }
}

String _$syncStoreHash() => r'8d90f69a46e05686f21357c848c4cdcbd368877f';

/// Every context's [SyncStore], kept for the life of the app so a context
/// left and come back to finds the same one.

@ProviderFor(syncStores)
final syncStoresProvider = SyncStoresProvider._();

/// Every context's [SyncStore], kept for the life of the app so a context
/// left and come back to finds the same one.

final class SyncStoresProvider
    extends $FunctionalProvider<SyncStores, SyncStores, SyncStores>
    with $Provider<SyncStores> {
  /// Every context's [SyncStore], kept for the life of the app so a context
  /// left and come back to finds the same one.
  SyncStoresProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncStoresProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncStoresHash();

  @$internal
  @override
  $ProviderElement<SyncStores> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncStores create(Ref ref) {
    return syncStores(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncStores value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncStores>(value),
    );
  }
}

String _$syncStoresHash() => r'f049444dcb5ab911859c3efd305b887b98afa50b';

/// Whether the active context's server is known to be out of reach, so
/// writes go straight to the outbox instead of waiting for a timeout. The
/// outbox replay (`core/offline/outbox.dart`) keeps it current.

@ProviderFor(ServerOffline)
final serverOfflineProvider = ServerOfflineProvider._();

/// Whether the active context's server is known to be out of reach, so
/// writes go straight to the outbox instead of waiting for a timeout. The
/// outbox replay (`core/offline/outbox.dart`) keeps it current.
final class ServerOfflineProvider
    extends $NotifierProvider<ServerOffline, bool> {
  /// Whether the active context's server is known to be out of reach, so
  /// writes go straight to the outbox instead of waiting for a timeout. The
  /// outbox replay (`core/offline/outbox.dart`) keeps it current.
  ServerOfflineProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverOfflineProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverOfflineHash();

  @$internal
  @override
  ServerOffline create() => ServerOffline();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$serverOfflineHash() => r'b829a43a9a05d6801110ca586e183dec30d206e4';

/// Whether the active context's server is known to be out of reach, so
/// writes go straight to the outbox instead of waiting for a timeout. The
/// outbox replay (`core/offline/outbox.dart`) keeps it current.

abstract class _$ServerOffline extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Writes made while the server cannot be reached, for the active context.

@ProviderFor(outbox)
final outboxProvider = OutboxProvider._();

/// Writes made while the server cannot be reached, for the active context.

final class OutboxProvider extends $FunctionalProvider<Outbox, Outbox, Outbox>
    with $Provider<Outbox> {
  /// Writes made while the server cannot be reached, for the active context.
  OutboxProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'outboxProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$outboxHash();

  @$internal
  @override
  $ProviderElement<Outbox> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Outbox create(Ref ref) {
    return outbox(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Outbox value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Outbox>(value),
    );
  }
}

String _$outboxHash() => r'e8afaa0cba8128f147888fd36acae5945501f3a9';

/// Projects and tasks for the active session.

@ProviderFor(tasksRepository)
final tasksRepositoryProvider = TasksRepositoryProvider._();

/// Projects and tasks for the active session.

final class TasksRepositoryProvider
    extends
        $FunctionalProvider<TasksRepository, TasksRepository, TasksRepository>
    with $Provider<TasksRepository> {
  /// Projects and tasks for the active session.
  TasksRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tasksRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tasksRepositoryHash();

  @$internal
  @override
  $ProviderElement<TasksRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  TasksRepository create(Ref ref) {
    return tasksRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasksRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasksRepository>(value),
    );
  }
}

String _$tasksRepositoryHash() => r'c1e5c343f453120460af334fbab512368e05ef42';

/// Drops what the active context saved about projects the reader may no
/// longer see, with them the offline selection.

@ProviderFor(projectEviction)
final projectEvictionProvider = ProjectEvictionProvider._();

/// Drops what the active context saved about projects the reader may no
/// longer see, with them the offline selection.

final class ProjectEvictionProvider
    extends
        $FunctionalProvider<ProjectEviction, ProjectEviction, ProjectEviction>
    with $Provider<ProjectEviction> {
  /// Drops what the active context saved about projects the reader may no
  /// longer see, with them the offline selection.
  ProjectEvictionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectEvictionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectEvictionHash();

  @$internal
  @override
  $ProviderElement<ProjectEviction> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProjectEviction create(Ref ref) {
    return projectEviction(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectEviction value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectEviction>(value),
    );
  }
}

String _$projectEvictionHash() => r'e3b05f8a6cd14c67568b9d2cdef2966620718f50';

/// What the task screen reads and changes, for the active session.

@ProviderFor(taskDetailRepository)
final taskDetailRepositoryProvider = TaskDetailRepositoryProvider._();

/// What the task screen reads and changes, for the active session.

final class TaskDetailRepositoryProvider
    extends
        $FunctionalProvider<
          TaskDetailRepository,
          TaskDetailRepository,
          TaskDetailRepository
        >
    with $Provider<TaskDetailRepository> {
  /// What the task screen reads and changes, for the active session.
  TaskDetailRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskDetailRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskDetailRepositoryHash();

  @$internal
  @override
  $ProviderElement<TaskDetailRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TaskDetailRepository create(Ref ref) {
    return taskDetailRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskDetailRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskDetailRepository>(value),
    );
  }
}

String _$taskDetailRepositoryHash() =>
    r'422712685ac06d7152519463bb51c9fd18a8a6bf';

/// Listings, quick and bulk actions and workflows for the active session.

@ProviderFor(taskListRepository)
final taskListRepositoryProvider = TaskListRepositoryProvider._();

/// Listings, quick and bulk actions and workflows for the active session.

final class TaskListRepositoryProvider
    extends
        $FunctionalProvider<
          TaskListRepository,
          TaskListRepository,
          TaskListRepository
        >
    with $Provider<TaskListRepository> {
  /// Listings, quick and bulk actions and workflows for the active session.
  TaskListRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'taskListRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$taskListRepositoryHash();

  @$internal
  @override
  $ProviderElement<TaskListRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TaskListRepository create(Ref ref) {
    return taskListRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TaskListRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TaskListRepository>(value),
    );
  }
}

String _$taskListRepositoryHash() =>
    r'3b8ecea31db4dafca9237ddb4ec0be3b78db6774';

/// View arrangements and saved filters for the active session.

@ProviderFor(viewPrefsRepository)
final viewPrefsRepositoryProvider = ViewPrefsRepositoryProvider._();

/// View arrangements and saved filters for the active session.

final class ViewPrefsRepositoryProvider
    extends
        $FunctionalProvider<
          ViewPrefsRepository,
          ViewPrefsRepository,
          ViewPrefsRepository
        >
    with $Provider<ViewPrefsRepository> {
  /// View arrangements and saved filters for the active session.
  ViewPrefsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'viewPrefsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$viewPrefsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ViewPrefsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ViewPrefsRepository create(Ref ref) {
    return viewPrefsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ViewPrefsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ViewPrefsRepository>(value),
    );
  }
}

String _$viewPrefsRepositoryHash() =>
    r'457916fcc7421ccd7812933e9cd6d4e73596cbcd';

/// Counts resets of the reader's view arrangements made away from the views,
/// such as from Settings. Views watch it, so an open board or My work reads
/// its arrangement again without either feature importing the other.

@ProviderFor(ArrangementResets)
final arrangementResetsProvider = ArrangementResetsProvider._();

/// Counts resets of the reader's view arrangements made away from the views,
/// such as from Settings. Views watch it, so an open board or My work reads
/// its arrangement again without either feature importing the other.
final class ArrangementResetsProvider
    extends $NotifierProvider<ArrangementResets, int> {
  /// Counts resets of the reader's view arrangements made away from the views,
  /// such as from Settings. Views watch it, so an open board or My work reads
  /// its arrangement again without either feature importing the other.
  ArrangementResetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'arrangementResetsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$arrangementResetsHash();

  @$internal
  @override
  ArrangementResets create() => ArrangementResets();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$arrangementResetsHash() => r'ecb976ccdb1aa1e85769b03cd41bfdd663b6ca8f';

/// Counts resets of the reader's view arrangements made away from the views,
/// such as from Settings. Views watch it, so an open board or My work reads
/// its arrangement again without either feature importing the other.

abstract class _$ArrangementResets extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The inbox, personal channels and the summary for the active session.

@ProviderFor(inboxRepository)
final inboxRepositoryProvider = InboxRepositoryProvider._();

/// The inbox, personal channels and the summary for the active session.

final class InboxRepositoryProvider
    extends
        $FunctionalProvider<InboxRepository, InboxRepository, InboxRepository>
    with $Provider<InboxRepository> {
  /// The inbox, personal channels and the summary for the active session.
  InboxRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'inboxRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$inboxRepositoryHash();

  @$internal
  @override
  $ProviderElement<InboxRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  InboxRepository create(Ref ref) {
    return inboxRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(InboxRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<InboxRepository>(value),
    );
  }
}

String _$inboxRepositoryHash() => r'6fd361e8fb5c9f4b72a4fec2c66a8ec3a5ffef3d';

/// Who the active credential is, for the active session.

@ProviderFor(identityRepository)
final identityRepositoryProvider = IdentityRepositoryProvider._();

/// Who the active credential is, for the active session.

final class IdentityRepositoryProvider
    extends
        $FunctionalProvider<
          IdentityRepository,
          IdentityRepository,
          IdentityRepository
        >
    with $Provider<IdentityRepository> {
  /// Who the active credential is, for the active session.
  IdentityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'identityRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$identityRepositoryHash();

  @$internal
  @override
  $ProviderElement<IdentityRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IdentityRepository create(Ref ref) {
    return identityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IdentityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IdentityRepository>(value),
    );
  }
}

String _$identityRepositoryHash() =>
    r'cb010e13c4ce381b2ac97c3cf10b7cbb5522efdf';

/// Project administration, custom fields and the reader's project stars,
/// for the active session.

@ProviderFor(projectsRepository)
final projectsRepositoryProvider = ProjectsRepositoryProvider._();

/// Project administration, custom fields and the reader's project stars,
/// for the active session.

final class ProjectsRepositoryProvider
    extends
        $FunctionalProvider<
          ProjectsRepository,
          ProjectsRepository,
          ProjectsRepository
        >
    with $Provider<ProjectsRepository> {
  /// Project administration, custom fields and the reader's project stars,
  /// for the active session.
  ProjectsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProjectsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProjectsRepository create(Ref ref) {
    return projectsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectsRepository>(value),
    );
  }
}

String _$projectsRepositoryHash() =>
    r'875edada776623e888cb7a2ca8661e0b2aef6c66';

/// The tenant's workflows, for the active session.

@ProviderFor(workflowsRepository)
final workflowsRepositoryProvider = WorkflowsRepositoryProvider._();

/// The tenant's workflows, for the active session.

final class WorkflowsRepositoryProvider
    extends
        $FunctionalProvider<
          WorkflowsRepository,
          WorkflowsRepository,
          WorkflowsRepository
        >
    with $Provider<WorkflowsRepository> {
  /// The tenant's workflows, for the active session.
  WorkflowsRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'workflowsRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$workflowsRepositoryHash();

  @$internal
  @override
  $ProviderElement<WorkflowsRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  WorkflowsRepository create(Ref ref) {
    return workflowsRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WorkflowsRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WorkflowsRepository>(value),
    );
  }
}

String _$workflowsRepositoryHash() =>
    r'9df84a2a32c991ad01e6c3d998f22b9f2ed15b3e';
