import 'dart:html' as html;
import '../domain/entities/user_settings.dart';

Future<void> saveToStorage(UserSettings settings) async {
  try {
    html.window.localStorage['pocket_arcade_isMuted'] = settings.isMuted.toString();
    html.window.localStorage['pocket_arcade_isHaptic'] = settings.isHapticEnabled.toString();
    html.window.localStorage['pocket_arcade_theme'] = settings.selectedTheme;
  } catch (e) {
    // In incognito or restricted settings, localStorage may throw.
  }
}

Future<UserSettings?> loadFromStorage() async {
  try {
    final muted = html.window.localStorage['pocket_arcade_isMuted'];
    final haptic = html.window.localStorage['pocket_arcade_isHaptic'];
    final theme = html.window.localStorage['pocket_arcade_theme'];

    if (muted == null && haptic == null && theme == null) return null;

    return UserSettings(
      isMuted: muted == 'true',
      isHapticEnabled: haptic != 'false',
      selectedTheme: theme ?? 'Default',
    );
  } catch (e) {
    return null;
  }
}
