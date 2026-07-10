import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/design_tokens.dart';
import '../../game_sdk/game_context.dart';
import '../domain/sudoku_engine.dart';
import '../domain/sudoku_state.dart';
import 'sudoku_viewmodel.dart';

class SudokuGameScreen extends ConsumerWidget {
  final GameContext context;

  const SudokuGameScreen({super.key, required this.context});

  @override
  Widget build(BuildContext ctx, WidgetRef ref) {
    final vm = ref.watch(sudokuViewModelProvider(context));
    final notifier = ref.read(sudokuViewModelProvider(context).notifier);
    final colors = AppColor.of(ctx);

    // Generating overlay
    if (vm.isGenerating) {
      return Scaffold(
        backgroundColor: colors.background,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: Spacing.lg),
              Text('Dang tao de bai...', style: AppFont.body.copyWith(color: colors.textSecondary)),
            ],
          ),
        ),
      );
    }

    // Difficulty picker (game not yet started)
    if (vm.puzzle.every((r) => r.every((c) => c == 0)) && !vm.isCompleted) {
      return _DifficultyPicker(colors: colors, onStart: notifier.startGame);
    }

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(ctx, vm, notifier, colors),
            const SizedBox(height: Spacing.sm),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.xl),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 500),
                          child: _SudokuGrid(vm: vm, notifier: notifier, colors: colors),
                        ),
                      ),
                      const SizedBox(height: Spacing.lg),
                      if (!vm.isCompleted) _buildActionRow(vm, notifier, colors),
                      const SizedBox(height: Spacing.md),
                      if (!vm.isCompleted) _NumberPad(notifier: notifier, colors: colors),
                      if (vm.isCompleted) _CompletionBanner(vm: vm, colors: colors),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext ctx, SudokuGameState vm,
      SudokuViewModel notifier, AppColor colors) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              notifier.pauseGame();
              Navigator.of(ctx).pop();
            },
            icon: Icon(Icons.arrow_back_ios_new, color: colors.textPrimary),
          ),
          Expanded(
            child: Column(
              children: [
                Text('Sudoku', style: AppFont.headline.copyWith(color: colors.textPrimary)),
                Text(vm.difficulty.label, style: AppFont.caption.copyWith(color: colors.textSecondary)),
              ],
            ),
          ),
          _TimerWidget(seconds: vm.elapsedSeconds, colors: colors),
          const SizedBox(width: Spacing.sm),
          if (!vm.isCompleted)
            IconButton(
              onPressed: vm.isPaused ? notifier.resumeGame : notifier.pauseGame,
              icon: Icon(
                vm.isPaused ? Icons.play_arrow : Icons.pause,
                color: colors.accentPrimary,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildActionRow(SudokuGameState vm, SudokuViewModel notifier, AppColor colors) {
    final hintsLeft = SudokuViewModel.maxHints - vm.hintsUsed;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.xxl),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ActionButton(
            icon: Icons.backspace_outlined,
            label: 'Xoa',
            colors: colors,
            onTap: notifier.eraseCell,
          ),
          _ActionButton(
            icon: Icons.lightbulb_outline,
            label: 'Goi y ($hintsLeft)',
            colors: colors,
            onTap: hintsLeft > 0 ? notifier.useHint : null,
          ),
        ],
      ),
    );
  }
}

// --------------------------------------------------------
// Difficulty Picker Screen
// --------------------------------------------------------
class _DifficultyPicker extends StatelessWidget {
  final AppColor colors;
  final void Function(SudokuDifficulty) onStart;

  const _DifficultyPicker({required this.colors, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: BackButton(color: colors.textPrimary),
        title: Text('Sudoku', style: AppFont.headline.copyWith(color: colors.textPrimary)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Chon do kho', style: AppFont.title.copyWith(color: colors.textPrimary)),
              const SizedBox(height: Spacing.xxxl),
              ...SudokuDifficulty.values.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: Spacing.lg),
                child: SizedBox(
                  width: 220,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: d == SudokuDifficulty.hard
                          ? colors.danger
                          : d == SudokuDifficulty.medium
                              ? colors.warning
                              : colors.success,
                      padding: const EdgeInsets.symmetric(vertical: Spacing.md),
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.md),
                    ),
                    onPressed: () => onStart(d),
                    child: Text(d.label,
                        style: AppFont.bodyBold.copyWith(color: Colors.white)),
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------
// Sudoku 9x9 Grid
// --------------------------------------------------------
class _SudokuGrid extends StatelessWidget {
  final SudokuGameState vm;
  final SudokuViewModel notifier;
  final AppColor colors;

  const _SudokuGrid({required this.vm, required this.notifier, required this.colors});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(builder: (ctx, constraints) {
        final size = constraints.maxWidth;
        final cellSize = size / 9;
        return Stack(
          children: [
            // Draw grid
            CustomPaint(
              size: Size(size, size),
              painter: _SudokuGridPainter(colors: colors),
            ),
            // Draw cells
            for (int r = 0; r < 9; r++)
              for (int c = 0; c < 9; c++)
                Positioned(
                  left: c * cellSize,
                  top: r * cellSize,
                  width: cellSize,
                  height: cellSize,
                  child: _SudokuCell(
                    row: r,
                    col: c,
                    value: vm.playerBoard[r][c],
                    isFixed: vm.isFixed[r][c],
                    hasConflict: vm.hasConflict[r][c],
                    isSelected: vm.selectedRow == r && vm.selectedCol == c,
                    isHighlighted: (vm.selectedRow == r || vm.selectedCol == c ||
                        (r ~/ 3 == vm.selectedRow ~/ 3 && c ~/ 3 == vm.selectedCol ~/ 3)),
                    selectedValue: vm.selectedRow >= 0 && vm.selectedCol >= 0
                        ? vm.playerBoard[vm.selectedRow][vm.selectedCol]
                        : 0,
                    colors: colors,
                    onTap: () => notifier.selectCell(r, c),
                  ),
                ),
          ],
        );
      }),
    );
  }
}

class _SudokuGridPainter extends CustomPainter {
  final AppColor colors;
  _SudokuGridPainter({required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / 9;

    final thinPaint = Paint()
      ..color = colors.border
      ..strokeWidth = 0.5;

    final thickPaint = Paint()
      ..color = colors.textSecondary
      ..strokeWidth = 2.0;

    // Draw all lines
    for (int i = 0; i <= 9; i++) {
      final isBox = i % 3 == 0;
      final paint = isBox ? thickPaint : thinPaint;
      // Horizontal
      canvas.drawLine(Offset(0, i * cellSize), Offset(size.width, i * cellSize), paint);
      // Vertical
      canvas.drawLine(Offset(i * cellSize, 0), Offset(i * cellSize, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(_SudokuGridPainter old) => old.colors != colors;
}

// --------------------------------------------------------
// Single Cell
// --------------------------------------------------------
class _SudokuCell extends StatelessWidget {
  final int row, col, value, selectedValue;
  final bool isFixed, hasConflict, isSelected, isHighlighted;
  final AppColor colors;
  final VoidCallback onTap;

  const _SudokuCell({
    required this.row,
    required this.col,
    required this.value,
    required this.isFixed,
    required this.hasConflict,
    required this.isSelected,
    required this.isHighlighted,
    required this.selectedValue,
    required this.colors,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    if (isSelected) {
      bgColor = colors.accentPrimary.withAlpha(80);
    } else if (hasConflict) {
      bgColor = colors.danger.withAlpha(40);
    } else if (isHighlighted) {
      bgColor = colors.accentPrimary.withAlpha(20);
    } else {
      bgColor = Colors.transparent;
    }

    // Highlight same digit as selected
    if (!isSelected && value != 0 && value == selectedValue) {
      bgColor = colors.accentPrimary.withAlpha(45);
    }

    Color textColor;
    if (hasConflict) {
      textColor = colors.danger;
    } else if (isFixed) {
      textColor = colors.textPrimary;
    } else {
      textColor = colors.accentPrimary;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: bgColor,
        alignment: Alignment.center,
        child: value == 0
            ? null
            : Text(
                '$value',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: isFixed ? FontWeight.w700 : FontWeight.w500,
                  color: textColor,
                  fontFamily: 'Nunito',
                ),
              ),
      ),
    );
  }
}

// --------------------------------------------------------
// Number Pad
// --------------------------------------------------------
class _NumberPad extends StatelessWidget {
  final SudokuViewModel notifier;
  final AppColor colors;

  const _NumberPad({required this.notifier, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      child: Wrap(
        spacing: Spacing.sm,
        runSpacing: Spacing.sm,
        alignment: WrapAlignment.center,
        children: List.generate(9, (i) {
          final n = i + 1;
          return GestureDetector(
            onTap: () => notifier.enterNumber(n),
            child: Container(
              width: 40,
              height: 52,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.sm,
                boxShadow: AppShadow.card,
              ),
              alignment: Alignment.center,
              child: Text(
                '$n',
                style: AppFont.headline.copyWith(color: colors.textPrimary),
              ),
            ),
          );
        }),
      ),
    );
  }
}

// --------------------------------------------------------
// Action Button (Erase / Hint)
// --------------------------------------------------------
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final AppColor colors;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.colors,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final active = onTap != null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: active ? 1.0 : 0.4,
        child: Column(
          children: [
            Icon(icon, color: colors.accentPrimary, size: 28),
            const SizedBox(height: 4),
            Text(label, style: AppFont.caption.copyWith(color: colors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------
// Timer widget
// --------------------------------------------------------
class _TimerWidget extends StatelessWidget {
  final int seconds;
  final AppColor colors;

  const _TimerWidget({required this.seconds, required this.colors});

  @override
  Widget build(BuildContext context) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    final text = '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    return Text(text, style: AppFont.numeric.copyWith(color: colors.textPrimary));
  }
}

// --------------------------------------------------------
// Completion Banner
// --------------------------------------------------------
class _CompletionBanner extends StatelessWidget {
  final SudokuGameState vm;
  final AppColor colors;

  const _CompletionBanner({required this.vm, required this.colors});

  @override
  Widget build(BuildContext context) {
    final base = vm.difficulty.baseScore;
    final score = (base - vm.elapsedSeconds).clamp(100, base);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: Spacing.lg),
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.success.withAlpha(30),
        borderRadius: AppRadius.lg,
        border: Border.all(color: colors.success, width: 1.5),
      ),
      child: Column(
        children: [
          Icon(Icons.emoji_events, color: colors.warning, size: 48),
          const SizedBox(height: Spacing.sm),
          Text('Hoan thanh!', style: AppFont.title.copyWith(color: colors.success)),
          const SizedBox(height: Spacing.xs),
          Text('Diem: $score', style: AppFont.headline.copyWith(color: colors.textPrimary)),
          const SizedBox(height: Spacing.lg),
          ElevatedButton.icon(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.home),
            label: const Text('Ve trang chu'),
          ),
        ],
      ),
    );
  }
}
