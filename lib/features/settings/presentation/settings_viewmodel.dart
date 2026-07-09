import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entities/user_settings.dart';
import '../domain/usecases/save_settings_usecase.dart';

part 'settings_viewmodel.g.dart';

@riverpod
class SettingsViewModel extends _$SettingsViewModel {
  @override
  FutureOr<UserSettings> build() {
    return ref.watch(saveSettingsUseCaseProvider).getSettings();
  }

  /// Cập nhật trạng thái âm thanh
  Future<void> updateMuted(bool value) async {
    final current = state.value;
    if (current == null) return;
    
    final updated = current.copyWith(isMuted: value);
    state = AsyncValue.data(updated);
    await ref.read(saveSettingsUseCaseProvider).execute(updated);
  }

  /// Cập nhật trạng thái rung phản hồi
  Future<void> updateHaptic(bool value) async {
    final current = state.value;
    if (current == null) return;
    
    final updated = current.copyWith(isHapticEnabled: value);
    state = AsyncValue.data(updated);
    await ref.read(saveSettingsUseCaseProvider).execute(updated);
  }

  /// Cập nhật giao diện chính
  Future<void> updateTheme(String value) async {
    final current = state.value;
    if (current == null) return;
    
    final updated = current.copyWith(selectedTheme: value);
    state = AsyncValue.data(updated);
    await ref.read(saveSettingsUseCaseProvider).execute(updated);
  }
}
