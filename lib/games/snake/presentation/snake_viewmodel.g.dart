// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'snake_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$snakeViewModelHash() => r'5a170d8c5df7c0c65954f9c78b980e7c32e0dd95';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$SnakeViewModel
    extends BuildlessAutoDisposeNotifier<SnakeGameState> {
  late final GameContext context;

  SnakeGameState build(
    GameContext context,
  );
}

/// See also [SnakeViewModel].
@ProviderFor(SnakeViewModel)
const snakeViewModelProvider = SnakeViewModelFamily();

/// See also [SnakeViewModel].
class SnakeViewModelFamily extends Family<SnakeGameState> {
  /// See also [SnakeViewModel].
  const SnakeViewModelFamily();

  /// See also [SnakeViewModel].
  SnakeViewModelProvider call(
    GameContext context,
  ) {
    return SnakeViewModelProvider(
      context,
    );
  }

  @override
  SnakeViewModelProvider getProviderOverride(
    covariant SnakeViewModelProvider provider,
  ) {
    return call(
      provider.context,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'snakeViewModelProvider';
}

/// See also [SnakeViewModel].
class SnakeViewModelProvider
    extends AutoDisposeNotifierProviderImpl<SnakeViewModel, SnakeGameState> {
  /// See also [SnakeViewModel].
  SnakeViewModelProvider(
    GameContext context,
  ) : this._internal(
          () => SnakeViewModel()..context = context,
          from: snakeViewModelProvider,
          name: r'snakeViewModelProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$snakeViewModelHash,
          dependencies: SnakeViewModelFamily._dependencies,
          allTransitiveDependencies:
              SnakeViewModelFamily._allTransitiveDependencies,
          context: context,
        );

  SnakeViewModelProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.context,
  }) : super.internal();

  final GameContext context;

  @override
  SnakeGameState runNotifierBuild(
    covariant SnakeViewModel notifier,
  ) {
    return notifier.build(
      context,
    );
  }

  @override
  Override overrideWith(SnakeViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: SnakeViewModelProvider._internal(
        () => create()..context = context,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        context: context,
      ),
    );
  }

  @override
  AutoDisposeNotifierProviderElement<SnakeViewModel, SnakeGameState>
      createElement() {
    return _SnakeViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SnakeViewModelProvider && other.context == context;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, context.hashCode);

    return _SystemHash.finish(hash);
  }
}

@Deprecated('Will be removed in 3.0. Use Ref instead')
// ignore: unused_element
mixin SnakeViewModelRef on AutoDisposeNotifierProviderRef<SnakeGameState> {
  /// The parameter `context` of this provider.
  GameContext get context;
}

class _SnakeViewModelProviderElement
    extends AutoDisposeNotifierProviderElement<SnakeViewModel, SnakeGameState>
    with SnakeViewModelRef {
  _SnakeViewModelProviderElement(super.provider);

  @override
  GameContext get context => (origin as SnakeViewModelProvider).context;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
