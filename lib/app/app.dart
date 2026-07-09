import 'package:flutter/material.dart';
import '../core/theme/design_tokens.dart';
import 'router.dart';

class PocketArcadeApp extends StatelessWidget {
  const PocketArcadeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Pocket Arcade',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: goRouter,
    );
  }
}
