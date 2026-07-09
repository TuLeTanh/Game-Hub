import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../game_sdk/game_context.dart';
import '../../snake/domain/entities/snake_state.dart';
import 'caro_viewmodel.dart';

class CaroGameScreen extends ConsumerWidget {
  final GameContext context;

  const CaroGameScreen({
    super.key,
    required this.context,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = AppColor.of(context);
    final gameState = ref.watch(caroViewModelProvider(this.context));
    final notifier = ref.read(caroViewModelProvider(this.context).notifier);

    // Xác định nội dung banner trạng thái
    String statusText = "PLAYER ${gameState.activeTurn}'S TURN";
    Color statusColor = colors.accentPrimary;
    if (gameState.winner != null) {
      if (gameState.winner == 'draw') {
        statusText = "IT'S A DRAW!";
        statusColor = colors.textSecondary;
      } else {
        statusText = "PLAYER ${gameState.winner} WINS!";
        statusColor = colors.success;
      }
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Status HUD banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: Spacing.md, horizontal: Spacing.lg),
              margin: const EdgeInsets.all(Spacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.md,
                boxShadow: AppShadow.card,
              ),
              child: Center(
                child: Text(
                  statusText,
                  style: AppFont.title.copyWith(color: statusColor),
                ),
              ),
            ),

            // Bàn cờ 15x15 Gomoku Board
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      padding: const EdgeInsets.all(Spacing.xs),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadius.lg,
                        border: Border.all(color: colors.border),
                        boxShadow: AppShadow.card,
                      ),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gameState.boardSize,
                          crossAxisSpacing: 1,
                          mainAxisSpacing: 1,
                        ),
                        itemCount: gameState.boardSize * gameState.boardSize,
                        itemBuilder: (ctx, index) {
                          final x = index % gameState.boardSize;
                          final y = index ~/ gameState.boardSize;
                          final piece = gameState.board[y][x];
                          final pos = GridPosition(x: x, y: y);

                          final isWinningCell = gameState.winningLine.contains(pos);

                          return InkWell(
                            onTap: piece == null && gameState.winner == null
                                ? () => notifier.placePiece(x, y)
                                : null,
                            child: Container(
                              decoration: BoxDecoration(
                                color: isWinningCell
                                    ? colors.success.withOpacity(0.2)
                                    : colors.surfaceElevated,
                                border: Border.all(color: colors.border.withOpacity(0.3), width: 0.5),
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(Spacing.xs),
                                  child: FittedBox(
                                    fit: BoxFit.contain,
                                    child: Text(
                                      piece ?? '',
                                      style: AppFont.headline.copyWith(
                                        color: piece == 'X'
                                            ? colors.accentPrimary
                                            : (piece == 'O' ? colors.warning : colors.textPrimary),
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Control Buttons
            Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      notifier.restartGame();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Restart'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.accentPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl, vertical: Spacing.md),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () {
                      notifier.pauseGame();
                      GoRouter.of(context).pop();
                    },
                    icon: const Icon(Icons.exit_to_app),
                    label: const Text('Exit'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.danger,
                      side: BorderSide(color: colors.danger),
                      padding: const EdgeInsets.symmetric(horizontal: Spacing.xl, vertical: Spacing.md),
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
