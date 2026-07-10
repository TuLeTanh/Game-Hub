import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/design_tokens.dart';
import '../../game_sdk/game_context.dart';
import '../domain/entities/caro_state.dart';
import 'caro_viewmodel.dart';
import '../../../core/audio/audio_service.dart';

class CaroGameScreen extends ConsumerStatefulWidget {
  final GameContext context;

  const CaroGameScreen({
    super.key,
    required this.context,
  });

  @override
  ConsumerState<CaroGameScreen> createState() => _CaroGameScreenState();
}

class _CaroGameScreenState extends ConsumerState<CaroGameScreen> {
  final TransformationController _transformationController = TransformationController();
  bool _isInitialized = false;
  static const double cellSize = 40.0;

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColor.of(context);
    final gameState = ref.watch(caroViewModelProvider(widget.context));
    final notifier = ref.read(caroViewModelProvider(widget.context).notifier);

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

            // Bàn cờ lớn Gomoku Board (Render bằng CustomPainter + InteractiveViewer)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
                child: Center(
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadius.lg,
                      border: Border.all(color: colors.border),
                      boxShadow: AppShadow.card,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: LayoutBuilder(
                      builder: (ctx, constraints) {
                        final viewportW = constraints.maxWidth;
                        final viewportH = constraints.maxHeight;
                        final boardW = gameState.boardSize * cellSize;
                        final boardH = gameState.boardSize * cellSize;

                        // Căn giữa góc nhìn vào tâm bàn cờ khi khởi tạo
                        if (!_isInitialized) {
                          const double initialScale = 0.6;
                          final tx = (viewportW / 2) - (boardW / 2) * initialScale;
                          final ty = (viewportH / 2) - (boardH / 2) * initialScale;
                          _transformationController.value = Matrix4.identity()
                            ..translate(tx, ty)
                            ..scale(initialScale);
                          _isInitialized = true;
                        }

                        return InteractiveViewer(
                          transformationController: _transformationController,
                          minScale: 0.15,
                          maxScale: 3.0,
                          constrained: false,
                          boundaryMargin: EdgeInsets.all(boardW * 0.25),
                          child: SizedBox(
                            width: boardW,
                            height: boardH,
                            child: GestureDetector(
                              onTapUp: (details) {
                                if (gameState.winner != null) return;
                                final localPos = details.localPosition;
                                final x = localPos.dx ~/ cellSize;
                                final y = localPos.dy ~/ cellSize;
                                if (x >= 0 && x < gameState.boardSize && y >= 0 && y < gameState.boardSize) {
                                  notifier.placePiece(x, y);
                                }
                              },
                              child: CustomPaint(
                                size: Size(boardW, boardH),
                                painter: CaroBoardPainter(
                                  gameState: gameState,
                                  colors: colors,
                                  cellSize: cellSize,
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

            // Control Buttons
            Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: () {
                      widget.context.audio.play(SoundEffect.tap);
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
                      widget.context.audio.play(SoundEffect.tap);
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

class CaroBoardPainter extends CustomPainter {
  final CaroGameState gameState;
  final AppColor colors;
  final double cellSize;

  CaroBoardPainter({
    required this.gameState,
    required this.colors,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = colors.border.withOpacity(0.3)
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    final boardSize = gameState.boardSize;

    // 1. Vẽ lưới bàn cờ nền
    for (int i = 0; i <= boardSize; i++) {
      final pos = i * cellSize;
      // Đường dọc
      canvas.drawLine(Offset(pos, 0), Offset(pos, size.height), gridPaint);
      // Đường ngang
      canvas.drawLine(Offset(0, pos), Offset(size.width, pos), gridPaint);
    }

    // 2. Vẽ Highlight đường thắng nếu có người thắng cuộc
    if (gameState.winner != null && gameState.winningLine.isNotEmpty) {
      final winHighlightPaint = Paint()
        ..color = colors.success.withOpacity(0.25)
        ..style = PaintingStyle.fill;

      for (final cell in gameState.winningLine) {
        final rect = Rect.fromLTWH(
          cell.x * cellSize,
          cell.y * cellSize,
          cellSize,
          cellSize,
        );
        canvas.drawRect(rect, winHighlightPaint);
      }
    }

    // 3. Vẽ các quân cờ đã đánh
    final xPaint = Paint()
      ..color = colors.accentPrimary
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final oPaint = Paint()
      ..color = colors.warning
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke;

    final double padding = cellSize * 0.22;

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        final piece = gameState.board[r][c];
        if (piece == null) continue;

        final left = c * cellSize + padding;
        final top = r * cellSize + padding;
        final right = (c + 1) * cellSize - padding;
        final bottom = (r + 1) * cellSize - padding;

        if (piece == 'X') {
          // Vẽ quân cờ X bằng 2 đường chéo chéo
          canvas.drawLine(Offset(left, top), Offset(right, bottom), xPaint);
          canvas.drawLine(Offset(right, top), Offset(left, bottom), xPaint);
        } else if (piece == 'O') {
          // Vẽ quân cờ O bằng đường tròn hình học
          final center = Offset((left + right) / 2, (top + bottom) / 2);
          final radius = (right - left) / 2;
          canvas.drawCircle(center, radius, oPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CaroBoardPainter oldDelegate) {
    return oldDelegate.gameState != gameState || oldDelegate.colors != colors;
  }
}
