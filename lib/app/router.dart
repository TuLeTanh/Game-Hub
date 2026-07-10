import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/design_tokens.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/statistics/presentation/statistics_screen.dart';
import '../features/achievement/presentation/achievement_screen.dart';
import 'game_launcher_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final goRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/home',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainTabScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/library',
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: '/statistics',
          builder: (context, state) => const StatisticsScreen(),
        ),
        GoRoute(
          path: '/achievements',
          builder: (context, state) => const AchievementScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
    // Chi tiết chơi game (Nằm ngoài ShellRoute để ẩn đi Bottom Tab Bar)
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/game/:gameId',
      builder: (context, state) {
        final gameId = state.pathParameters['gameId'] ?? 'unknown';
        return GameLauncherScreen(gameId: gameId);
      },
    ),
  ],
);

class MainTabScaffold extends StatelessWidget {
  final Widget child;

  const MainTabScaffold({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColor.of(context);
    final routerState = GoRouterState.of(context);
    final location = routerState.uri.path;

    // Tính toán tab đang chọn dựa trên đường dẫn routing
    int selectedIndex = 0;
    if (location.startsWith('/library')) {
      selectedIndex = 1;
    } else if (location.startsWith('/statistics')) {
      selectedIndex = 2;
    } else if (location.startsWith('/achievements')) {
      selectedIndex = 3;
    } else if (location.startsWith('/settings')) {
      selectedIndex = 4;
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/home');
              break;
            case 1:
              context.go('/library');
              break;
            case 2:
              context.go('/statistics');
              break;
            case 3:
              context.go('/achievements');
              break;
            case 4:
              context.go('/settings');
              break;
          }
        },
        backgroundColor: colors.surface,
        indicatorColor: colors.accentPrimary.withOpacity(0.12),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.sports_esports_outlined),
            selectedIcon: Icon(Icons.sports_esports),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events),
            label: 'Achievements',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
