import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/event_bus/event_bus_service.dart';
import '../core/registry/game_registry.dart';
import '../core/statistics/statistics_service.dart';
import '../infrastructure/database/save_repository_impl.dart';
import '../games/game_sdk/game_context.dart';
import '../core/audio/audio_service.dart';
import '../core/haptic/haptic_service.dart';

class GameLauncherScreen extends ConsumerWidget {
  final String gameId;

  const GameLauncherScreen({
    super.key,
    required this.gameId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registry = ref.watch(gameRegistryProvider);
    final allIds = registry.allGames.map((g) => g.gameId).toList();
    print('DEBUG GameLauncher: looking up gameId="$gameId", registered=${allIds}');
    final game = registry.getGame(gameId);

    if (game == null) {
      print('DEBUG GameLauncher: GAME NOT FOUND! gameId="$gameId" not in $allIds');
      return Scaffold(
        body: Center(
          child: Text('Game $gameId not found!'),
        ),
      );
    }

    // Khởi tạo GameContext inject toàn bộ core services cho game
    final gameContext = GameContext(
      gameId: gameId,
      statistics: ref.watch(statisticsServiceProvider),
      audio: ref.watch(audioServiceProvider),
      haptic: ref.watch(hapticServiceProvider),
      eventBus: ref.watch(eventBusProvider),
      storage: ref.watch(saveRepositoryProvider),
    );

    return game.buildGameView(gameContext);
  }
}
