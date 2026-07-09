import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/design_tokens.dart';
import '../features/settings/presentation/settings_viewmodel.dart';
import 'router.dart';

class PocketArcadeApp extends ConsumerWidget {
  const PocketArcadeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsState = ref.watch(settingsViewModelProvider);

    final themeMode = settingsState.maybeWhen(
      data: (settings) {
        switch (settings.selectedTheme) {
          case 'Light':
            return ThemeMode.light;
          case 'Dark':
            return ThemeMode.dark;
          default:
            return ThemeMode.system;
        }
      },
      orElse: () => ThemeMode.system,
    );

    return MaterialApp.router(
      title: 'Pocket Arcade',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: goRouter,
    );
  }
}
