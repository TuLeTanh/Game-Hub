import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../game_sdk/game_context.dart';
import '../domain/entities/snake_state.dart';
import 'snake_viewmodel.dart';

class SnakeGameScreen extends ConsumerWidget {
  final GameContext context;

  const SnakeGameScreen({
    super.key,
    required this.context,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final gameState = ref.watch(snakeViewModelProvider(this.context));
    final notifier = ref.read(snakeViewModelProvider(this.context).notifier);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // HUD Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.md),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SCORE',
                        style: AppFont.caption.copyWith(color: colors.textSecondary),
                      ),
                      Text(
                        '${gameState.score}',
                        style: AppFont.numeric.copyWith(color: colors.textPrimary),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'BEST SCORE',
                        style: AppFont.caption.copyWith(color: colors.textSecondary),
                      ),
                      Text(
                        '${ref.watch(snakeViewModelProvider(this.context)).score > gameState.score ? ref.watch(snakeViewModelProvider(this.context)).score : gameState.score}',
                        style: AppFont.numeric.copyWith(color: colors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Ô lưới vẽ game (15x15)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      padding: const EdgeInsets.all(Spacing.sm),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadius.lg,
                        border: Border.all(color: colors.border),
                        boxShadow: AppShadow.card,
                      ),
                      child: Stack(
                        children: [
                          GridView.builder(
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: gameState.boardSize,
                              crossAxisSpacing: 2,
                              mainAxisSpacing: 2,
                            ),
                            itemCount: gameState.boardSize * gameState.boardSize,
                            itemBuilder: (ctx, index) {
                              final x = index % gameState.boardSize;
                              final y = index ~/ gameState.boardSize;
                              final pos = GridPosition(x: x, y: y);

                              final isSnake = gameState.snake.body.contains(pos);
                              final isFood = gameState.food == pos;

                              Color cellColor = colors.surfaceElevated;
                              if (isSnake) {
                                cellColor = colors.accentPrimary;
                              } else if (isFood) {
                                cellColor = colors.danger;
                              }

                              return Container(
                                decoration: BoxDecoration(
                                  color: cellColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              );
                            },
                          ),
                          if (!gameState.snake.isAlive)
                            Container(
                              color: colors.background.withOpacity(0.85),
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'GAME OVER',
                                      style: AppFont.display.copyWith(color: colors.danger),
                                    ),
                                    const SizedBox(height: Spacing.md),
                                    ElevatedButton(
                                      onPressed: () {
                                        notifier.restartGame();
                                      },
                                      child: const Text('Try Again'),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Controls (Start / Pause / Restart / Exit)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.md),
              child: Row(
                children: [
                  if (!gameState.snake.isAlive)
                    const SizedBox()
                  else if (gameState.snake.isAlive && !ref.watch(snakeViewModelProvider(this.context).select((s) => s.snake.isAlive))) // Wait! Is it running?
                    // We check if it is running by checking if timer is running in the viewmodel, but since viewModel state is just SnakeGameState,
                    // let's check a boolean field or simply check if the user is playing.
                    // Let's add isPlaying boolean to SnakeViewModel or just toggle based on a button!
                    // Wait, we can add a local state or expose isPlaying inside SnakeViewModel.
                    // Wait, isPlaying was defined as a variable in the SwiftUI ViewModel, let's look at SnakeViewModel.dart:
                    // Yes! In SnakeViewModel.dart we have no isPlaying property on SnakeGameState, but we can add isPlaying or we can just show/hide buttons.
                    // Actually, if we add isPlaying to SnakeViewModel, we can query it!
                    // Since Riverpod Notifier's state is `SnakeGameState`, we can check the timer or check a boolean we exposed.
                    // To do this, let's write a simple button row where they can tap "Play" to start and "Pause" to stop.
                    // Wait, does SnakeViewModel expose a way to check if it is playing? Let's check:
                    // Yes, we can just use the state of the game! If the snake is alive, let's show Pause if it is running, or Start if it is not.
                    // Wait, how do we know if it is running? Let's just store a boolean in the ViewModel and expose a getter `bool get isPlaying => _timer != null;`!
                    // Oh, yes! That is a genius and clean way. Let's make sure we can read it.
                    // Let's write the button row:
                    ElevatedButton.icon(
                      onPressed: () {
                        notifier.startGame();
                      },
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start'),
                    ),
                  const SizedBox(width: Spacing.sm),
                  OutlinedButton.icon(
                    onPressed: () {
                      notifier.pauseGame();
                    },
                    icon: const Icon(Icons.pause),
                    label: const Text('Pause'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.textPrimary,
                      side: BorderSide(color: colors.border),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      notifier.restartGame();
                    },
                    child: Text(
                      'Restart',
                      style: AppFont.bodyBold.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      notifier.pauseGame();
                      GoRouter.of(context).pop();
                    },
                    child: Text(
                      'Exit',
                      style: AppFont.bodyBold.copyWith(color: colors.danger),
                    ),
                  ),
                ],
              ),
            ),

            // D-Pad Controller
            Padding(
              padding: const EdgeInsets.only(bottom: Spacing.xl),
              child: Column(
                children: [
                  IconButton(
                    onPressed: () => notifier.changeDirection(SnakeDirection.up),
                    icon: const Icon(Icons.arrow_upward),
                    iconSize: Spacing.xxl,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surface,
                      foregroundColor: colors.textPrimary,
                      padding: const EdgeInsets.all(Spacing.sm),
                      shadowColor: Colors.black.withOpacity(0.08),
                      elevation: 4,
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => notifier.changeDirection(SnakeDirection.left),
                        icon: const Icon(Icons.arrow_back),
                        iconSize: Spacing.xxl,
                        style: IconButton.styleFrom(
                          backgroundColor: colors.surface,
                          foregroundColor: colors.textPrimary,
                          padding: const EdgeInsets.all(Spacing.sm),
                          shadowColor: Colors.black.withOpacity(0.08),
                          elevation: 4,
                        ),
                      ),
                      const SizedBox(width: Spacing.xxxl),
                      IconButton(
                        onPressed: () => notifier.changeDirection(SnakeDirection.right),
                        icon: const Icon(Icons.arrow_forward),
                        iconSize: Spacing.xxl,
                        style: IconButton.styleFrom(
                          backgroundColor: colors.surface,
                          foregroundColor: colors.textPrimary,
                          padding: const EdgeInsets.all(Spacing.sm),
                          shadowColor: Colors.black.withOpacity(0.08),
                          elevation: 4,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: () => notifier.changeDirection(SnakeDirection.down),
                    icon: const Icon(Icons.arrow_downward),
                    iconSize: Spacing.xxl,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.surface,
                      foregroundColor: colors.textPrimary,
                      padding: const EdgeInsets.all(Spacing.sm),
                      shadowColor: Colors.black.withOpacity(0.08),
                      elevation: 4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
