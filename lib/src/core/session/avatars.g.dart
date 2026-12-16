// GENERATED CODE - DO NOT MODIFY BY HAND

// SPDX-License-Identifier: AGPL-3.0-or-later

part of 'avatars.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Pictures of the active connection's actors, kept while it stays active.

@ProviderFor(avatarRepository)
final avatarRepositoryProvider = AvatarRepositoryProvider._();

/// Pictures of the active connection's actors, kept while it stays active.

final class AvatarRepositoryProvider
    extends
        $FunctionalProvider<
          AvatarRepository,
          AvatarRepository,
          AvatarRepository
        >
    with $Provider<AvatarRepository> {
  /// Pictures of the active connection's actors, kept while it stays active.
  AvatarRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarRepositoryHash();

  @$internal
  @override
  $ProviderElement<AvatarRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AvatarRepository create(Ref ref) {
    return avatarRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AvatarRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AvatarRepository>(value),
    );
  }
}

String _$avatarRepositoryHash() => r'300daffd374ce4031bdaa009801901be6ba229ae';

/// The picture of actor [actorId] whose digest is [digest]; a new digest
/// reads it again.

@ProviderFor(actorAvatarImage)
final actorAvatarImageProvider = ActorAvatarImageFamily._();

/// The picture of actor [actorId] whose digest is [digest]; a new digest
/// reads it again.

final class ActorAvatarImageProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The picture of actor [actorId] whose digest is [digest]; a new digest
  /// reads it again.
  ActorAvatarImageProvider._({
    required ActorAvatarImageFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'actorAvatarImageProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$actorAvatarImageHash();

  @override
  String toString() {
    return r'actorAvatarImageProvider'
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
    return actorAvatarImage(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ActorAvatarImageProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$actorAvatarImageHash() => r'790e6f48e45e1077163ba62bc393e1674b910246';

/// The picture of actor [actorId] whose digest is [digest]; a new digest
/// reads it again.

final class ActorAvatarImageFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (String, String)> {
  ActorAvatarImageFamily._()
    : super(
        retry: null,
        name: r'actorAvatarImageProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The picture of actor [actorId] whose digest is [digest]; a new digest
  /// reads it again.

  ActorAvatarImageProvider call(String actorId, String digest) =>
      ActorAvatarImageProvider._(argument: (actorId, digest), from: this);

  @override
  String toString() => r'actorAvatarImageProvider';
}

/// Whether the active server has actor pictures, judged by its version.

@ProviderFor(avatarsSupported)
final avatarsSupportedProvider = AvatarsSupportedProvider._();

/// Whether the active server has actor pictures, judged by its version.

final class AvatarsSupportedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the active server has actor pictures, judged by its version.
  AvatarsSupportedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'avatarsSupportedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$avatarsSupportedHash();

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    return avatarsSupported(ref);
  }
}

String _$avatarsSupportedHash() => r'7e03f39d8820e79ad21b881708cb4a74d1a0d1c9';
