// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'project_icons.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The uploaded icon of project [projectKey] on the active connection, whose
/// digest is [digest]; a new digest reads the new image.

@ProviderFor(projectIconImage)
final projectIconImageProvider = ProjectIconImageFamily._();

/// The uploaded icon of project [projectKey] on the active connection, whose
/// digest is [digest]; a new digest reads the new image.

final class ProjectIconImageProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The uploaded icon of project [projectKey] on the active connection, whose
  /// digest is [digest]; a new digest reads the new image.
  ProjectIconImageProvider._({
    required ProjectIconImageFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'projectIconImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectIconImageHash();

  @override
  String toString() {
    return r'projectIconImageProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (String, String);
    return projectIconImage(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectIconImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectIconImageHash() => r'25ab390eadda133845fb65ebb3e82e4ca3caef5a';

/// The uploaded icon of project [projectKey] on the active connection, whose
/// digest is [digest]; a new digest reads the new image.

final class ProjectIconImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (String, String)> {
  ProjectIconImageFamily._()
    : super(
        retry: null,
        name: r'projectIconImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The uploaded icon of project [projectKey] on the active connection, whose
  /// digest is [digest]; a new digest reads the new image.

  ProjectIconImageProvider call(String projectKey, String digest) =>
      ProjectIconImageProvider._(argument: (projectKey, digest), from: this);

  @override
  String toString() => r'projectIconImageProvider';
}
