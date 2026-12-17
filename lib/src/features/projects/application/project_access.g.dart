// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'project_access.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Whether project [key] is restricted and who holds a grant on it, read
/// again whenever who may use a project changes.

@ProviderFor(ProjectAccessGrants)
final projectAccessGrantsProvider = ProjectAccessGrantsFamily._();

/// Whether project [key] is restricted and who holds a grant on it, read
/// again whenever who may use a project changes.
final class ProjectAccessGrantsProvider
    extends $AsyncNotifierProvider<ProjectAccessGrants, ProjectAccess> {
  /// Whether project [key] is restricted and who holds a grant on it, read
  /// again whenever who may use a project changes.
  ProjectAccessGrantsProvider._({
    required ProjectAccessGrantsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectAccessGrantsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectAccessGrantsHash();

  @override
  String toString() {
    return r'projectAccessGrantsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProjectAccessGrants create() => ProjectAccessGrants();

  @override
  bool operator ==(Object other) {
    return other is ProjectAccessGrantsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectAccessGrantsHash() =>
    r'b9dd3ab142610d49796df70f58337edcd1ef7149';

/// Whether project [key] is restricted and who holds a grant on it, read
/// again whenever who may use a project changes.

final class ProjectAccessGrantsFamily extends $Family
    with
        $ClassFamilyOverride<
          ProjectAccessGrants,
          AsyncValue<ProjectAccess>,
          ProjectAccess,
          FutureOr<ProjectAccess>,
          String
        > {
  ProjectAccessGrantsFamily._()
    : super(
        retry: null,
        name: r'projectAccessGrantsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether project [key] is restricted and who holds a grant on it, read
  /// again whenever who may use a project changes.

  ProjectAccessGrantsProvider call(String key) =>
      ProjectAccessGrantsProvider._(argument: key, from: this);

  @override
  String toString() => r'projectAccessGrantsProvider';
}

/// Whether project [key] is restricted and who holds a grant on it, read
/// again whenever who may use a project changes.

abstract class _$ProjectAccessGrants extends $AsyncNotifier<ProjectAccess> {
  late final _$args = ref.$arg as String;
  String get key => _$args;

  FutureOr<ProjectAccess> build(String key);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ProjectAccess>, ProjectAccess>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ProjectAccess>, ProjectAccess>,
              AsyncValue<ProjectAccess>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The people and agents a grant may name, from the tenant's directory.

@ProviderFor(grantCandidates)
final grantCandidatesProvider = GrantCandidatesProvider._();

/// The people and agents a grant may name, from the tenant's directory.

final class GrantCandidatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Actor>>,
          List<Actor>,
          FutureOr<List<Actor>>
        >
    with $FutureModifier<List<Actor>>, $FutureProvider<List<Actor>> {
  /// The people and agents a grant may name, from the tenant's directory.
  GrantCandidatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'grantCandidatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$grantCandidatesHash();

  @$internal
  @override
  $FutureProviderElement<List<Actor>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Actor>> create(Ref ref) {
    return grantCandidates(ref);
  }
}

String _$grantCandidatesHash() => r'3cdcdd876f105276b8422c805c480a3861ee7c34';
