import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_arcade/games/sudoku/domain/sudoku_engine.dart';

void main() {
  group('SudokuSolver.countSolutions', () {
    // A known fully solved valid 9x9 board
    final fullBoard = [
      [5, 3, 4, 6, 7, 8, 9, 1, 2],
      [6, 7, 2, 1, 9, 5, 3, 4, 8],
      [1, 9, 8, 3, 4, 2, 5, 6, 7],
      [8, 5, 9, 7, 6, 1, 4, 2, 3],
      [4, 2, 6, 8, 5, 3, 7, 9, 1],
      [7, 1, 3, 9, 2, 4, 8, 5, 6],
      [9, 6, 1, 5, 3, 7, 2, 8, 4],
      [2, 8, 7, 4, 1, 9, 6, 3, 5],
      [3, 4, 5, 2, 8, 6, 1, 7, 9],
    ];

    test('A fully filled valid board has exactly 1 solution', () {
      final count = SudokuSolver.countSolutions(fullBoard);
      expect(count, equals(1));
    });

    test('Input board is not mutated after countSolutions call', () {
      // Capture the board state before
      final original = List.generate(9, (r) => List<int>.from(fullBoard[r]));

      SudokuSolver.countSolutions(fullBoard);

      // Verify the board is unchanged
      for (int r = 0; r < 9; r++) {
        for (int c = 0; c < 9; c++) {
          expect(fullBoard[r][c], equals(original[r][c]),
              reason: 'Cell [$r][$c] was mutated: expected ${original[r][c]}, got ${fullBoard[r][c]}');
        }
      }
    });

    test('Empty board has >= 2 solutions (capped return)', () {
      final emptyBoard = List.generate(9, (_) => List.filled(9, 0));
      final count = SudokuSolver.countSolutions(emptyBoard);
      // Should be 2 since we early-stop at 2
      expect(count, equals(2));
    });

    test('Board with one cell blank has exactly 1 solution', () {
      // Remove one cell from a solved board
      final puzzle = List.generate(9, (r) => List<int>.from(fullBoard[r]));
      puzzle[8][8] = 0; // Remove the last cell (value was 9)

      final count = SudokuSolver.countSolutions(puzzle);
      expect(count, equals(1));
    });
  });

  group('SudokuGenerator.generatePuzzle', () {
    test('Generated easy puzzle has exactly 1 solution', () {
      final (puzzle, _) = SudokuGenerator.generatePuzzle(SudokuDifficulty.easy);
      final count = SudokuSolver.countSolutions(puzzle);
      expect(count, equals(1));
    });

    test('Generated medium puzzle has exactly 1 solution', () {
      final (puzzle, _) = SudokuGenerator.generatePuzzle(SudokuDifficulty.medium);
      final count = SudokuSolver.countSolutions(puzzle);
      expect(count, equals(1));
    });
  });
}
