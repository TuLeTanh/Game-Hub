import '../domain/entities/user_settings.dart';

Future<void> saveToStorage(UserSettings settings) async {
  // SQLite handles persistence natively, no-op here.
}

Future<UserSettings?> loadFromStorage() async {
  // SQLite handles persistence natively, no-op here.
  return null;
}
