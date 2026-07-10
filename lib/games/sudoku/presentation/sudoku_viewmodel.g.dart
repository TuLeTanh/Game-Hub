// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sudoku_viewmodel.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$sudokuViewModelHash() => r'0484ad0a17ae124068bd6e84a324b4f6e9f78fab';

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

abstract class _$SudokuViewModel
    extends BuildlessAutoDisposeNotifier<SudokuGameState> {
  late final GameContext context;

  SudokuGameState build(
    GameContext context,
  );
}

/// See also [SudokuViewModel].
@ProviderFor(SudokuViewModel)
const sudokuViewModelProvider = SudokuViewModelFamily();

/// See also [SudokuViewModel].
class SudokuViewModelFamily extends Family<SudokuGameState> {
  /// See also [SudokuViewModel].
  const SudokuViewModelFamily();

  /// See also [SudokuViewModel].
  SudokuViewModelProvider call(
    GameContext context,
  ) {
    return SudokuViewModelProvider(
      context,
    );
  }

  @override
  SudokuViewModelProvider getProviderOverride(
    covariant SudokuViewModelProvider provider,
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
  String? get name => r'sudokuViewModelProvider';
}

/// See also [SudokuViewModel].
class SudokuViewModelProvider
    extends AutoDisposeNotifierProviderImpl<SudokuViewModel, SudokuGameState> {
  /// See also [SudokuViewModel].
  SudokuViewModelProvider(
    GameContext context,
  ) : this._internal(
          () => SudokuViewModel()..context = context,
          from: sudokuViewModelProvider,
          name: r'sudokuViewModelProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$sudokuViewModelHash,
          dependencies: SudokuViewModelFamily._dependencies,
          allTransitiveDependencies:
              SudokuViewModelFamily._allTransitiveDependencies,
          context: context,
        );

  SudokuViewModelProvider._internal(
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
  SudokuGameState runNotifierBuild(
    covariant SudokuViewModel notifier,
  ) {
    return notifier.build(
      context,
    );
  }

  @override
  Override overrideWith(SudokuViewModel Function() create) {
    return ProviderOverride(
      origin: this,
      override: SudokuViewModelProvider._internal(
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
  AutoDisposeNotifierProviderElement<SudokuViewModel, SudokuGameState>
      createElement() {
    return _SudokuViewModelProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is SudokuViewModelProvider && other.context == context;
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
mixin SudokuViewModelRef on AutoDisposeNotifierProviderRef<SudokuGameState> {
  /// The parameter `context` of this provider.
  GameContext get context;
}

class _SudokuViewModelProviderElement
    extends AutoDisposeNotifierProviderElement<SudokuViewModel, SudokuGameState>
    with SudokuViewModelRef {
  _SudokuViewModelProviderElement(super.provider);

  @override
  GameContext get context => (origin as SudokuViewModelProvider).context;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
