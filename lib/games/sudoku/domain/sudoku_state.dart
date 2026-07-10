import 'sudoku_engine.dart';

// ============================================================
// SudokuGameState — complete game state, JSON-serializable
// ============================================================
class SudokuGameState {
  /// The original puzzle (0 = blank cell for player to fill)
  final List<List<int>> puzzle;

  /// The full correct solution
  final List<List<int>> solution;

  /// The player's current board (0 = unfilled)
  final List<List<int>> playerBoard;

  /// Fixed cells from the original puzzle (cannot be edited)
  final List<List<bool>> isFixed;

  /// Cells with conflicts (same row/col/box as another identical number)
  final List<List<bool>> hasConflict;

  final SudokuDifficulty difficulty;
  final int elapsedSeconds;
  final int selectedRow;
  final int selectedCol;
  final int hintsUsed;
  final bool isCompleted;
  final bool isPaused;
  final bool isGenerating;

  const SudokuGameState({
    required this.puzzle,
    required this.solution,
    required this.playerBoard,
    required this.isFixed,
    required this.hasConflict,
    required this.difficulty,
    required this.elapsedSeconds,
    required this.selectedRow,
    required this.selectedCol,
    required this.hintsUsed,
    required this.isCompleted,
    required this.isPaused,
    required this.isGenerating,
  });

  factory SudokuGameState.initial() {
    return SudokuGameState(
      puzzle: List.generate(9, (_) => List.filled(9, 0)),
      solution: List.generate(9, (_) => List.filled(9, 0)),
      playerBoard: List.generate(9, (_) => List.filled(9, 0)),
      isFixed: List.generate(9, (_) => List.filled(9, false)),
      hasConflict: List.generate(9, (_) => List.filled(9, false)),
      difficulty: SudokuDifficulty.medium,
      elapsedSeconds: 0,
      selectedRow: -1,
      selectedCol: -1,
      hintsUsed: 0,
      isCompleted: false,
      isPaused: false,
      isGenerating: false,
    );
  }

  SudokuGameState copyWith({
    List<List<int>>? puzzle,
    List<List<int>>? solution,
    List<List<int>>? playerBoard,
    List<List<bool>>? isFixed,
    List<List<bool>>? hasConflict,
    SudokuDifficulty? difficulty,
    int? elapsedSeconds,
    int? selectedRow,
    int? selectedCol,
    int? hintsUsed,
    bool? isCompleted,
    bool? isPaused,
    bool? isGenerating,
  }) {
    return SudokuGameState(
      puzzle: puzzle ?? this.puzzle,
      solution: solution ?? this.solution,
      playerBoard: playerBoard ?? this.playerBoard,
      isFixed: isFixed ?? this.isFixed,
      hasConflict: hasConflict ?? this.hasConflict,
      difficulty: difficulty ?? this.difficulty,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      selectedRow: selectedRow ?? this.selectedRow,
      selectedCol: selectedCol ?? this.selectedCol,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      isCompleted: isCompleted ?? this.isCompleted,
      isPaused: isPaused ?? this.isPaused,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }

  /// Serialize to JSON for auto-save
  Map<String, dynamic> toJson() {
    return {
      'puzzle': puzzle.map((r) => r.toList()).toList(),
      'solution': solution.map((r) => r.toList()).toList(),
      'playerBoard': playerBoard.map((r) => r.toList()).toList(),
      'isFixed': isFixed.map((r) => r.toList()).toList(),
      'difficulty': difficulty.key,
      'elapsedSeconds': elapsedSeconds,
      'hintsUsed': hintsUsed,
    };
  }

  factory SudokuGameState.fromJson(Map<String, dynamic> json) {
    List<List<int>> parseBoard(dynamic raw) =>
        (raw as List).map((r) => (r as List).map((v) => v as int).toList()).toList();

    List<List<bool>> parseBoolGrid(dynamic raw) =>
        (raw as List).map((r) => (r as List).map((v) => v as bool).toList()).toList();

    final puzzle = parseBoard(json['puzzle']);
    final solution = parseBoard(json['solution']);
    final playerBoard = parseBoard(json['playerBoard']);
    final isFixed = parseBoolGrid(json['isFixed']);
    final difficulty = SudokuDifficultyExt.fromKey(json['difficulty'] as String);

    // Recompute conflicts after load
    final conflicts = List.generate(9, (_) => List.filled(9, false));
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final val = playerBoard[r][c];
        if (val != 0) {
          conflicts[r][c] = SudokuGameState.checkConflict(playerBoard, r, c, val);
        }
      }
    }

    return SudokuGameState(
      puzzle: puzzle,
      solution: solution,
      playerBoard: playerBoard,
      isFixed: isFixed,
      hasConflict: conflicts,
      difficulty: difficulty,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      selectedRow: -1,
      selectedCol: -1,
      hintsUsed: json['hintsUsed'] as int? ?? 0,
      isCompleted: false,
      isPaused: false,
      isGenerating: false,
    );
  }

  static bool checkConflict(List<List<int>> board, int r, int c, int val) {
    for (int i = 0; i < 9; i++) {
      if (i != c && board[r][i] == val) return true;
      if (i != r && board[i][c] == val) return true;
    }
    int boxR = (r ~/ 3) * 3;
    int boxC = (c ~/ 3) * 3;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (boxR + i != r && boxC + j != c &&
            board[boxR + i][boxC + j] == val) {
          return true;
        }
      }
    }
    return false;
  }
}
