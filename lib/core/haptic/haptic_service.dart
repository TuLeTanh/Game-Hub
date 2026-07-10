import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/settings_viewmodel.dart';

abstract class HapticService {
  Future<void> lightImpact();
  Future<void> mediumImpact();
  Future<void> heavyImpact();
}

final hapticServiceProvider = Provider<HapticService>((ref) {
  return HapticServiceImpl(ref);
});

class HapticServiceImpl implements HapticService {
  final Ref _ref;

  HapticServiceImpl(this._ref);

  bool get _isEnabled {
    final settingsAsync = _ref.read(settingsViewModelProvider);
    return settingsAsync.value?.isHapticEnabled ?? true;
  }

  @override
  Future<void> lightImpact() async {
    if (!_isEnabled) return;
    await HapticFeedback.lightImpact();
  }

  @override
  Future<void> mediumImpact() async {
    if (!_isEnabled) return;
    await HapticFeedback.mediumImpact();
  }

  @override
  Future<void> heavyImpact() async {
    if (!_isEnabled) return;
    await HapticFeedback.heavyImpact();
  }
}
