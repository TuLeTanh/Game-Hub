// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'caro_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$caroViewModelHash() => r'11b350c556068e90c4ca695e200bfa50d4d41cde';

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

abstract class _$CaroViewModel
    extends BuildlessAutoDisposeNotifier<CaroGameState> {
  late final GameContext context;

  CaroGameState build(
    GameContext context,
  );
}

/// See also [CaroViewModel].
@ProviderFor(CaroViewModel)
const caroViewModelProvider = CaroViewModelFamily();

/// See also [CaroViewModel].
class CaroViewModelFamily extends Family<CaroGameState> {
  /// See also [CaroViewModel].
  const CaroViewModelFamily();

  /// See also [CaroViewModel].
  CaroViewModelProvider call(
    GameContext context,
  ) {
    return CaroViewModelProvider(
      context,
    );
  }

  @override
  CaroViewModelProvider getProviderOverride(
    covariant CaroViewModelProvider provider,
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
  String? get name => r'caroViewModelProvider';
}

/// See also [CaroViewModel].
class CaroViewModelProvider
    extends AutoDisposeNotifierProviderImpl<CaroViewModel, CaroGameState> {
  /// See also [CaroViewModel].
  CaroViewModelProvider(
    GameContext context,
  ) : this._internal(
          () => CaroViewModel()..context = context,
          from: caroViewModelProvider,
          name: r'caroViewModelProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$caroViewModelHash,
          dependencies: CaroViewModelFamily._dependencies,
          allTransitiveDependencies:
              CaroViewModelFamily._allTransitiveDependencies,
          context: context,
        );

  CaroViewModelProvider._internal(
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
  CaroGameState runNotifierBuild(
    covariant CaroViewModel notifier,
  ) {
    return notifier.build(
      context,
    );
  }

  @override
  Override overrideWith(CaroViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: CaroViewModelProvider._internal(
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
  AutoDisposeNotifierProviderElement<CaroViewModel, CaroGameState>
      createElement() {
    return _CaroViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is CaroViewModelProvider && other.context == context;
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
mixin CaroViewModelRef on AutoDisposeNotifierProviderRef<CaroGameState> {
  /// The parameter `context` of this provider.
  GameContext get context;
}

class _CaroViewModelProviderElement
    extends AutoDisposeNotifierProviderElement<CaroViewModel, CaroGameState>
    with CaroViewModelRef {
  _CaroViewModelProviderElement(super.provider);

  @override
  GameContext get context => (origin as CaroViewModelProvider).context;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
