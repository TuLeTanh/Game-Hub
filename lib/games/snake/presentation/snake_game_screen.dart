import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../game_sdk/game_context.dart';
import '../domain/entities/snake_state.dart';
import 'snake_viewmodel.dart';
import '../../../core/audio/audio_service.dart';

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
                                        this.context.audio.play(SoundEffect.tap);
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
                  else ...[
                    if (!gameState.isPlaying)
                      ElevatedButton.icon(
                        onPressed: () {
                          this.context.audio.play(SoundEffect.tap);
                          notifier.startGame();
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text('Start'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: () {
                          this.context.audio.play(SoundEffect.tap);
                          notifier.pauseGame();
                        },
                        icon: const Icon(Icons.pause),
                        label: const Text('Pause'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.textPrimary,
                          side: BorderSide(color: colors.border),
                        ),
                      ),
                  ],
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      this.context.audio.play(SoundEffect.tap);
                      notifier.restartGame();
                    },
                    child: Text(
                      'Restart',
                      style: AppFont.bodyBold.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      this.context.audio.play(SoundEffect.tap);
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
