class UserSettings {
  final bool isMuted;
  final bool isHapticEnabled;
  final String selectedTheme;

  const UserSettings({
    required this.isMuted,
    required this.isHapticEnabled,
    required this.selectedTheme,
  });

  UserSettings copyWith({
    bool? isMuted,
    bool? isHapticEnabled,
    String? selectedTheme,
  }) {
    return UserSettings(
      isMuted: isMuted ?? this.isMuted,
      isHapticEnabled: isHapticEnabled ?? this.isHapticEnabled,
      selectedTheme: selectedTheme ?? this.selectedTheme,
    );
  }
}
