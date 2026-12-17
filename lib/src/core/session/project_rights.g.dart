// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'project_rights.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What the reader may do in the project [key], from the role the server
/// gives it there. A project the server answers as not found gives nothing;
/// one it cannot be asked about falls back to the tenant access.

@ProviderFor(projectRights)
final projectRightsProvider = ProjectRightsFamily._();

/// What the reader may do in the project [key], from the role the server
/// gives it there. A project the server answers as not found gives nothing;
/// one it cannot be asked about falls back to the tenant access.

final class ProjectRightsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProjectRights>,
          ProjectRights,
          FutureOr<ProjectRights>
        >
    with $FutureModifier<ProjectRights>, $FutureProvider<ProjectRights> {
  /// What the reader may do in the project [key], from the role the server
  /// gives it there. A project the server answers as not found gives nothing;
  /// one it cannot be asked about falls back to the tenant access.
  ProjectRightsProvider._({
    required ProjectRightsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectRightsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectRightsHash();

  @override
  String toString() {
    return r'projectRightsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProjectRights> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProjectRights> create(Ref ref) {
    final argument = this.argument as String;
    return projectRights(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectRightsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectRightsHash() => r'362b23d9ae97b5e9c0184c93c5dac48b9ec2b845';

/// What the reader may do in the project [key], from the role the server
/// gives it there. A project the server answers as not found gives nothing;
/// one it cannot be asked about falls back to the tenant access.

final class ProjectRightsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProjectRights>, String> {
  ProjectRightsFamily._()
    : super(
        retry: null,
        name: r'projectRightsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the reader may do in the project [key], from the role the server
  /// gives it there. A project the server answers as not found gives nothing;
  /// one it cannot be asked about falls back to the tenant access.

  ProjectRightsProvider call(String key) =>
      ProjectRightsProvider._(argument: key, from: this);

  @override
  String toString() => r'projectRightsProvider';
}

/// [projectRightsProvider] as a value a screen can draw with at once: the
/// tenant access until the project's role is read, and everything while
/// neither can be read, as the server still decides.

@ProviderFor(projectRightsNow)
final projectRightsNowProvider = ProjectRightsNowFamily._();

/// [projectRightsProvider] as a value a screen can draw with at once: the
/// tenant access until the project's role is read, and everything while
/// neither can be read, as the server still decides.

final class ProjectRightsNowProvider
    extends $FunctionalProvider<ProjectRights, ProjectRights, ProjectRights>
    with $Provider<ProjectRights> {
  /// [projectRightsProvider] as a value a screen can draw with at once: the
  /// tenant access until the project's role is read, and everything while
  /// neither can be read, as the server still decides.
  ProjectRightsNowProvider._({
    required ProjectRightsNowFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'projectRightsNowProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectRightsNowHash();

  @override
  String toString() {
    return r'projectRightsNowProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ProjectRights> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ProjectRights create(Ref ref) {
    final argument = this.argument as String;
    return projectRightsNow(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectRights value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectRights>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectRightsNowProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectRightsNowHash() => r'4c25e39464d78d6d8cd705e926d5db847e63054f';

/// [projectRightsProvider] as a value a screen can draw with at once: the
/// tenant access until the project's role is read, and everything while
/// neither can be read, as the server still decides.

final class ProjectRightsNowFamily extends $Family
    with $FunctionalFamilyOverride<ProjectRights, String> {
  ProjectRightsNowFamily._()
    : super(
        retry: null,
        name: r'projectRightsNowProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [projectRightsProvider] as a value a screen can draw with at once: the
  /// tenant access until the project's role is read, and everything while
  /// neither can be read, as the server still decides.

  ProjectRightsNowProvider call(String key) =>
      ProjectRightsNowProvider._(argument: key, from: this);

  @override
  String toString() => r'projectRightsNowProvider';
}

/// Whether the active server has per-project roles and grants, judged by its
/// version.

@ProviderFor(projectAccessSupported)
final projectAccessSupportedProvider = ProjectAccessSupportedProvider._();

/// Whether the active server has per-project roles and grants, judged by its
/// version.

final class ProjectAccessSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the active server has per-project roles and grants, judged by its
  /// version.
  ProjectAccessSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectAccessSupportedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectAccessSupportedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return projectAccessSupported(ref);
  }
}

String _$projectAccessSupportedHash() =>
    r'581c43e55d34734b902d74fe29b7dbeece39741a';
