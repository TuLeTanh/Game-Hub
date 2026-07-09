import '../entities/user_settings.dart';

abstract class SettingsRepository {
  /// Đọc các thiết lập người dùng hiện tại
  Future<UserSettings> loadSettings();
  
  /// Lưu cấu hình thiết lập mới
  Future<void> saveSettings(UserSettings settings);
}
