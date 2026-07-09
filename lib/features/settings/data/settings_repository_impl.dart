import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/app_database.dart';
import '../../../infrastructure/database/save_repository_impl.dart';
import '../../settings/domain/entities/user_settings.dart';
import '../../settings/domain/repositories/settings_repository.dart';
import 'settings_storage_helper.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SettingsRepositoryImpl(db);
});

class SettingsRepositoryImpl implements SettingsRepository {
  final AppDatabase db;

  SettingsRepositoryImpl(this.db);

  @override
  Future<UserSettings> loadSettings() async {
    // Thử load từ localStorage trước (cho môi trường Web)
    final saved = await loadFromStorage();
    if (saved != null) {
      return saved;
    }

    try {
      final mutedRow = await (db.select(db.settings)..where((tbl) => tbl.key.equals('isMuted'))).getSingleOrNull();
      final hapticRow = await (db.select(db.settings)..where((tbl) => tbl.key.equals('isHaptic'))).getSingleOrNull();
      final themeRow = await (db.select(db.settings)..where((tbl) => tbl.key.equals('theme'))).getSingleOrNull();

      if (mutedRow == null && hapticRow == null && themeRow == null) {
        // Chưa có dữ liệu -> tự tạo giá trị mặc định (sound = true, haptic = true, theme = system) và lưu DB
        const defaultSettings = UserSettings(
          isMuted: false,          // sound = true -> isMuted = false
          isHapticEnabled: true,   // haptic = true -> isHapticEnabled = true
          selectedTheme: 'Default', // theme = system -> selectedTheme = Default
        );
        await saveSettings(defaultSettings);
        return defaultSettings;
      }

      return UserSettings(
        isMuted: mutedRow?.value == 'true',
        isHapticEnabled: hapticRow?.value != 'false', // Mặc định bật rung
        selectedTheme: themeRow?.value ?? 'Default',
      );
    } catch (e, stack) {
      // Bắt mọi lỗi DB (bao gồm cả lỗi kết nối sql.js trên web) để tránh crash/lỗi đỏ
      debugPrint('SETTINGS DB ERROR: $e\n$stack');
      return const UserSettings(
        isMuted: false,
        isHapticEnabled: true,
        selectedTheme: 'Default',
      );
    }
  }

  @override
  Future<void> saveSettings(UserSettings settings) async {
    // Lưu vào localStorage trước (cho môi trường Web)
    await saveToStorage(settings);

    try {
      await db.into(db.settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: 'isMuted', value: settings.isMuted.toString()),
      );
      await db.into(db.settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: 'isHaptic', value: settings.isHapticEnabled.toString()),
      );
      await db.into(db.settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: 'theme', value: settings.selectedTheme),
      );
    } catch (e, stack) {
      debugPrint('SETTINGS SAVE DB ERROR: $e\n$stack');
    }
  }
}
