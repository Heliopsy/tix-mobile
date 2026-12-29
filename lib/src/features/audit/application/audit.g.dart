// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'audit.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the audit log screen is narrowed to.

@ProviderFor(AuditFilter)
final auditFilterProvider = AuditFilterProvider._();

/// What the audit log screen is narrowed to.
final class AuditFilterProvider
    extends $NotifierProvider<AuditFilter, AuditQuery> {
  /// What the audit log screen is narrowed to.
  AuditFilterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'auditFilterProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$auditFilterHash();

  @$internal
  @override
  AuditFilter create() => AuditFilter();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AuditQuery value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AuditQuery>(value),
    );
  }
}

String _$auditFilterHash() => r'94a2c3a6d9c31d2a6895bb28c9dbb3c2d7e1c2b4';

/// What the audit log screen is narrowed to.

abstract class _$AuditFilter extends $Notifier<AuditQuery> {
  AuditQuery build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AuditQuery, AuditQuery>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AuditQuery, AuditQuery>,
              AuditQuery,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The audit entries matching [query], newest first, a page at a time.

@ProviderFor(AuditLog)
final auditLogProvider = AuditLogFamily._();

/// The audit entries matching [query], newest first, a page at a time.
final class AuditLogProvider
    extends $AsyncNotifierProvider<AuditLog, Paged<AuditEntry>> {
  /// The audit entries matching [query], newest first, a page at a time.
  AuditLogProvider._({
    required AuditLogFamily super.from,
    required AuditQuery super.argument,
  }) : super(
         retry: null,
         name: r'auditLogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$auditLogHash();

  @override
  String toString() {
    return r'auditLogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AuditLog create() => AuditLog();

  @override
  bool operator ==(Object other) {
    return other is AuditLogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$auditLogHash() => r'61edbc5932177d412ef73a370609303a30e4e89c';

/// The audit entries matching [query], newest first, a page at a time.

final class AuditLogFamily extends $Family
    with
        $ClassFamilyOverride<
          AuditLog,
          AsyncValue<Paged<AuditEntry>>,
          Paged<AuditEntry>,
          FutureOr<Paged<AuditEntry>>,
          AuditQuery
        > {
  AuditLogFamily._()
    : super(
        retry: null,
        name: r'auditLogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The audit entries matching [query], newest first, a page at a time.

  AuditLogProvider call(AuditQuery query) =>
      AuditLogProvider._(argument: query, from: this);

  @override
  String toString() => r'auditLogProvider';
}

/// The audit entries matching [query], newest first, a page at a time.

abstract class _$AuditLog extends $AsyncNotifier<Paged<AuditEntry>> {
  late final _$args = ref.$arg as AuditQuery;
  AuditQuery get query => _$args;

  FutureOr<Paged<AuditEntry>> build(AuditQuery query);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<Paged<AuditEntry>>, Paged<AuditEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Paged<AuditEntry>>, Paged<AuditEntry>>,
              AsyncValue<Paged<AuditEntry>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The entry the audit log shows in detail, by its sequence number; null
/// when none is picked.

@ProviderFor(AuditSelection)
final auditSelectionProvider = AuditSelectionProvider._();

/// The entry the audit log shows in detail, by its sequence number; null
/// when none is picked.
final class AuditSelectionProvider
    extends $NotifierProvider<AuditSelection, int?> {
  /// The entry the audit log shows in detail, by its sequence number; null
  /// when none is picked.
  AuditSelectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'auditSelectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$auditSelectionHash();

  @$internal
  @override
  AuditSelection create() => AuditSelection();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$auditSelectionHash() => r'2e7bf9af29bdea31a2c328cd5126f55e2638c261';

/// The entry the audit log shows in detail, by its sequence number; null
/// when none is picked.

abstract class _$AuditSelection extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The tenant's actors by id, to name who made a change and to pick one to
/// narrow the log to. An entry carries only the actor's id.

@ProviderFor(auditActors)
final auditActorsProvider = AuditActorsProvider._();

/// The tenant's actors by id, to name who made a change and to pick one to
/// narrow the log to. An entry carries only the actor's id.

final class AuditActorsProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, Actor>>,
          Map<String, Actor>,
          FutureOr<Map<String, Actor>>
        >
    with
        $FutureModifier<Map<String, Actor>>,
        $FutureProvider<Map<String, Actor>> {
  /// The tenant's actors by id, to name who made a change and to pick one to
  /// narrow the log to. An entry carries only the actor's id.
  AuditActorsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'auditActorsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$auditActorsHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, Actor>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, Actor>> create(Ref ref) {
    return auditActors(ref);
  }
}

String _$auditActorsHash() => r'960d3512b9aaf8f9d71c1c3a89f123b7c33efcf5';

/// The activity filter expression Activity shows, as the reader built it.

@ProviderFor(ActivityExpression)
final activityExpressionProvider = ActivityExpressionProvider._();

/// The activity filter expression Activity shows, as the reader built it.
final class ActivityExpressionProvider
    extends $NotifierProvider<ActivityExpression, String> {
  /// The activity filter expression Activity shows, as the reader built it.
  ActivityExpressionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityExpressionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityExpressionHash();

  @$internal
  @override
  ActivityExpression create() => ActivityExpression();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$activityExpressionHash() =>
    r'cf3ff8fb6dc3cfb10335ce67b9970d32a6ab66e7';

/// The activity filter expression Activity shows, as the reader built it.

abstract class _$ActivityExpression extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The entries matching the activity filter [filter], newest first, each
/// with tix's display words and, from a server that marks them, its runs,
/// a page at a time. Any live event may mean a new entry, so each reloads
/// the first page.

@ProviderFor(ActivityFeed)
final activityFeedProvider = ActivityFeedFamily._();

/// The entries matching the activity filter [filter], newest first, each
/// with tix's display words and, from a server that marks them, its runs,
/// a page at a time. Any live event may mean a new entry, so each reloads
/// the first page.
final class ActivityFeedProvider
    extends $AsyncNotifierProvider<ActivityFeed, Paged<AuditEntry>> {
  /// The entries matching the activity filter [filter], newest first, each
  /// with tix's display words and, from a server that marks them, its runs,
  /// a page at a time. Any live event may mean a new entry, so each reloads
  /// the first page.
  ActivityFeedProvider._({
    required ActivityFeedFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'activityFeedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activityFeedHash();

  @override
  String toString() {
    return r'activityFeedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ActivityFeed create() => ActivityFeed();

  @override
  bool operator ==(Object other) {
    return other is ActivityFeedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activityFeedHash() => r'ccfc906c9a61cf1c0cb9172ed5c537efa82b9f69';

/// The entries matching the activity filter [filter], newest first, each
/// with tix's display words and, from a server that marks them, its runs,
/// a page at a time. Any live event may mean a new entry, so each reloads
/// the first page.

final class ActivityFeedFamily extends $Family
    with
        $ClassFamilyOverride<
          ActivityFeed,
          AsyncValue<Paged<AuditEntry>>,
          Paged<AuditEntry>,
          FutureOr<Paged<AuditEntry>>,
          String
        > {
  ActivityFeedFamily._()
    : super(
        retry: null,
        name: r'activityFeedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The entries matching the activity filter [filter], newest first, each
  /// with tix's display words and, from a server that marks them, its runs,
  /// a page at a time. Any live event may mean a new entry, so each reloads
  /// the first page.

  ActivityFeedProvider call(String filter) =>
      ActivityFeedProvider._(argument: filter, from: this);

  @override
  String toString() => r'activityFeedProvider';
}

/// The entries matching the activity filter [filter], newest first, each
/// with tix's display words and, from a server that marks them, its runs,
/// a page at a time. Any live event may mean a new entry, so each reloads
/// the first page.

abstract class _$ActivityFeed extends $AsyncNotifier<Paged<AuditEntry>> {
  late final _$args = ref.$arg as String;
  String get filter => _$args;

  FutureOr<Paged<AuditEntry>> build(String filter);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<Paged<AuditEntry>>, Paged<AuditEntry>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Paged<AuditEntry>>, Paged<AuditEntry>>,
              AsyncValue<Paged<AuditEntry>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// Which term of [filter] tix refuses, by index, asking tix about each
/// term on its own as the web does; null when none is refused alone.

@ProviderFor(activityBadTerm)
final activityBadTermProvider = ActivityBadTermFamily._();

/// Which term of [filter] tix refuses, by index, asking tix about each
/// term on its own as the web does; null when none is refused alone.

final class ActivityBadTermProvider
    extends $FunctionalProvider<AsyncValue<int?>, int?, FutureOr<int?>>
    with $FutureModifier<int?>, $FutureProvider<int?> {
  /// Which term of [filter] tix refuses, by index, asking tix about each
  /// term on its own as the web does; null when none is refused alone.
  ActivityBadTermProvider._({
    required ActivityBadTermFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'activityBadTermProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$activityBadTermHash();

  @override
  String toString() {
    return r'activityBadTermProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<int?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<int?> create(Ref ref) {
    final argument = this.argument as String;
    return activityBadTerm(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ActivityBadTermProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$activityBadTermHash() => r'58f7df749e9dbe5ec6e9d77e62af99b0c9ca2cb8';

/// Which term of [filter] tix refuses, by index, asking tix about each
/// term on its own as the web does; null when none is refused alone.

final class ActivityBadTermFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<int?>, String> {
  ActivityBadTermFamily._()
    : super(
        retry: null,
        name: r'activityBadTermProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Which term of [filter] tix refuses, by index, asking tix about each
  /// term on its own as the web does; null when none is refused alone.

  ActivityBadTermProvider call(String filter) =>
      ActivityBadTermProvider._(argument: filter, from: this);

  @override
  String toString() => r'activityBadTermProvider';
}

/// What an activity filter can be built from, from tix.

@ProviderFor(activityFacets)
final activityFacetsProvider = ActivityFacetsProvider._();

/// What an activity filter can be built from, from tix.

final class ActivityFacetsProvider
    extends
        $FunctionalProvider<
          AsyncValue<AuditFacets>,
          AuditFacets,
          FutureOr<AuditFacets>
        >
    with $FutureModifier<AuditFacets>, $FutureProvider<AuditFacets> {
  /// What an activity filter can be built from, from tix.
  ActivityFacetsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityFacetsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityFacetsHash();

  @$internal
  @override
  $FutureProviderElement<AuditFacets> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AuditFacets> create(Ref ref) {
    return activityFacets(ref);
  }
}

String _$activityFacetsHash() => r'7329476c33897e51efe4828a19b64b0f9c459fb2';

/// The reader's projects, to offer and to draw a project term.

@ProviderFor(activityProjects)
final activityProjectsProvider = ActivityProjectsProvider._();

/// The reader's projects, to offer and to draw a project term.

final class ActivityProjectsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Project>>,
          List<Project>,
          FutureOr<List<Project>>
        >
    with $FutureModifier<List<Project>>, $FutureProvider<List<Project>> {
  /// The reader's projects, to offer and to draw a project term.
  ActivityProjectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activityProjectsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activityProjectsHash();

  @$internal
  @override
  $FutureProviderElement<List<Project>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Project>> create(Ref ref) {
    return activityProjects(ref);
  }
}

String _$activityProjectsHash() => r'6cc2906a226308f5bfe95fb19510848b4a9731ff';
