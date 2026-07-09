import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_repository_impl.dart';
import '../entities/user_settings.dart';
import '../repositories/settings_repository.dart';

final saveSettingsUseCaseProvider = Provider<SaveSettingsUseCase>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return SaveSettingsUseCase(ref.read(settingsRepositoryProvider));
});

class SaveSettingsUseCase {
  final SettingsRepository repository;

  SaveSettingsUseCase(this.repository);

  Future<UserSettings> getSettings() {
    return repository.loadSettings();
  }

  Future<void> execute(UserSettings settings) {
    return repository.saveSettings(settings);
  }
}
