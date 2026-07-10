import 'dart:math';

// ============================================================
// SudokuSolver — backtracking solver using a cloned working board
// ============================================================
class SudokuSolver {
  /// Counts the number of valid solutions for [board].
  /// Returns immediately once 2 solutions are found (early-stop for performance).
  /// IMPORTANT: This method NEVER mutates the input [board].
  static int countSolutions(List<List<int>> board) {
    // Clone to never touch the original board
    final workingBoard = List.generate(9, (r) => List<int>.from(board[r]));
    int solutions = 0;

    bool solve(int r, int c) {
      if (r == 9) {
        solutions++;
        return solutions >= 2;
      }
      int nextR = c == 8 ? r + 1 : r;
      int nextC = c == 8 ? 0 : c + 1;

      if (workingBoard[r][c] != 0) {
        return solve(nextR, nextC);
      }

      for (int val = 1; val <= 9; val++) {
        if (isValid(workingBoard, r, c, val)) {
          workingBoard[r][c] = val;
          if (solve(nextR, nextC)) return true;
          workingBoard[r][c] = 0;
        }
      }
      return false;
    }

    solve(0, 0);
    return solutions;
  }

  /// Returns true if [val] can be placed at [board][r][c] without violating rules.
  static bool isValid(List<List<int>> board, int r, int c, int val) {
    for (int i = 0; i < 9; i++) {
      if (board[r][i] == val) return false;
      if (board[i][c] == val) return false;
    }
    int boxR = (r ~/ 3) * 3;
    int boxC = (c ~/ 3) * 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[boxR + i][boxC + j] == val) return false;
      }
    }
    return true;
  }
}

// ============================================================
// SudokuGenerator — fills a full board, then removes cells
// while guaranteeing unique solution via countSolutions
// ============================================================
class SudokuGenerator {
  /// Generates a fully solved Sudoku board using random backtracking.
  static List<List<int>> generateFullBoard() {
    final board = List.generate(9, (_) => List<int>.filled(9, 0));
    final random = Random();

    bool fill(int r, int c) {
      if (r == 9) return true;

      int nextR = c == 8 ? r + 1 : r;
      int nextC = c == 8 ? 0 : c + 1;

      final numbers = List.generate(9, (i) => i + 1)..shuffle(random);
      for (final val in numbers) {
        if (SudokuSolver.isValid(board, r, c, val)) {
          board[r][c] = val;
          if (fill(nextR, nextC)) return true;
          board[r][c] = 0;
        }
      }
      return false;
    }

    fill(0, 0);
    return board;
  }

  /// Generates a puzzle with a guaranteed unique solution.
  /// Returns (puzzle, solution).
  static (List<List<int>> puzzle, List<List<int>> solution) generatePuzzle(
      SudokuDifficulty difficulty) {
    final fullBoard = generateFullBoard();
    final puzzleBoard = List.generate(9, (r) => List<int>.from(fullBoard[r]));

    final targetCells = switch (difficulty) {
      SudokuDifficulty.easy => 45,
      SudokuDifficulty.medium => 35,
      SudokuDifficulty.hard => 28,
    };

    final random = Random();
    final positions = List.generate(81, (i) => i)..shuffle(random);

    int removedCount = 0;
    final maxToRemove = 81 - targetCells;

    for (final pos in positions) {
      if (removedCount >= maxToRemove) break;

      final r = pos ~/ 9;
      final c = pos % 9;

      final backupValue = puzzleBoard[r][c];
      puzzleBoard[r][c] = 0;

      // Keep this cell blank only if the board still has exactly 1 unique solution
      if (SudokuSolver.countSolutions(puzzleBoard) == 1) {
        removedCount++;
      } else {
        puzzleBoard[r][c] = backupValue;
      }
    }

    return (puzzleBoard, fullBoard);
  }
}

// ============================================================
// Difficulty enum
// ============================================================
enum SudokuDifficulty { easy, medium, hard }

extension SudokuDifficultyExt on SudokuDifficulty {
  String get label => switch (this) {
        SudokuDifficulty.easy => 'De',
        SudokuDifficulty.medium => 'Trung Binh',
        SudokuDifficulty.hard => 'Kho',
      };

  String get key => switch (this) {
        SudokuDifficulty.easy => 'easy',
        SudokuDifficulty.medium => 'medium',
        SudokuDifficulty.hard => 'hard',
      };

  static SudokuDifficulty fromKey(String key) => switch (key) {
        'easy' => SudokuDifficulty.easy,
        'hard' => SudokuDifficulty.hard,
        _ => SudokuDifficulty.medium,
      };

  int get baseScore => switch (this) {
        SudokuDifficulty.easy => 500,
        SudokuDifficulty.medium => 1000,
        SudokuDifficulty.hard => 2000,
      };
}
