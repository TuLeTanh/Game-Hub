import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/audio/audio_service.dart';
import '../../../core/event_bus/event_bus_service.dart';
import '../../game_sdk/game_context.dart';
import '../domain/sudoku_engine.dart';
import '../domain/sudoku_state.dart';

part 'sudoku_viewmodel.g.dart';

@riverpod
class SudokuViewModel extends _$SudokuViewModel {
  late GameContext _context;
  Timer? _timer;
  static const int maxHints = 3;

  @override
  SudokuGameState build(GameContext context) {
    _context = context;
    ref.onDispose(_dispose);
    _initGame();
    return SudokuGameState.initial();
  }

  Future<void> _initGame() async {
    // Try to resume a saved game first
    final saved = await _context.storage.loadGameState(_context.gameId);
    if (saved != null) {
      try {
        final loadedState = SudokuGameState.fromJson(saved.state);
        state = loadedState.copyWith(isPaused: true);
        return;
      } catch (_) {
        // Corrupted save — start fresh
      }
    }
    // No save found — show difficulty picker (isGenerating = false, isCompleted = false)
    // The screen should prompt the user to pick a difficulty before generating
  }

  /// Called when user picks a difficulty and starts the game
  Future<void> startGame(SudokuDifficulty difficulty) async {
    // Show loading indicator while generating
    state = state.copyWith(isGenerating: true, difficulty: difficulty);

    // Run in a compute isolate to avoid blocking UI on Hard mode
    final result = await compute(_generatePuzzleIsolate, difficulty.key);

    final puzzle = result.$1;
    final solution = result.$2;

    final isFixed = List.generate(9, (r) =>
        List.generate(9, (c) => puzzle[r][c] != 0));
    final playerBoard = List.generate(9, (r) => List<int>.from(puzzle[r]));
    final conflicts = List.generate(9, (_) => List.filled(9, false));

    state = SudokuGameState(
      puzzle: puzzle,
      solution: solution,
      playerBoard: playerBoard,
      isFixed: isFixed,
      hasConflict: conflicts,
      difficulty: difficulty,
      elapsedSeconds: 0,
      selectedRow: -1,
      selectedCol: -1,
      hintsUsed: 0,
      isCompleted: false,
      isPaused: false,
      isGenerating: false,
    );

    _startTimer();
  }

  /// Compute-compatible static function for puzzle generation
  static (List<List<int>>, List<List<int>>) _generatePuzzleIsolate(String diffKey) {
    final diff = SudokuDifficultyExt.fromKey(diffKey);
    return SudokuGenerator.generatePuzzle(diff);
  }

  void selectCell(int r, int c) {
    if (state.isCompleted || state.isPaused || state.isGenerating) return;
    state = state.copyWith(selectedRow: r, selectedCol: c);
  }

  void enterNumber(int val) {
    final r = state.selectedRow;
    final c = state.selectedCol;
    if (r < 0 || c < 0) return;
    if (state.isFixed[r][c]) return;
    if (state.isCompleted || state.isPaused || state.isGenerating) return;

    // Place the number
    final newBoard = List.generate(9, (row) => List<int>.from(state.playerBoard[row]));
    newBoard[r][c] = val;

    // Recompute conflicts for the whole board
    final newConflicts = _recomputeConflicts(newBoard);

    final newState = state.copyWith(
      playerBoard: newBoard,
      hasConflict: newConflicts,
    );

    _context.audio.play(SoundEffect.tap);

    // Check completion
    if (_isComplete(newBoard, newConflicts)) {
      state = newState.copyWith(isCompleted: true);
      _handleGameFinished();
    } else {
      state = newState;
      _autoSave();
    }
  }

  void eraseCell() {
    final r = state.selectedRow;
    final c = state.selectedCol;
    if (r < 0 || c < 0) return;
    if (state.isFixed[r][c]) return;
    if (state.isCompleted || state.isPaused || state.isGenerating) return;

    final newBoard = List.generate(9, (row) => List<int>.from(state.playerBoard[row]));
    newBoard[r][c] = 0;
    final newConflicts = _recomputeConflicts(newBoard);

    state = state.copyWith(playerBoard: newBoard, hasConflict: newConflicts);
    _autoSave();
  }

  void useHint() {
    if (state.hintsUsed >= maxHints) return;
    if (state.isCompleted || state.isPaused || state.isGenerating) return;

    // Find all unfilled/wrong cells
    final emptyCells = <(int, int)>[];
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (!state.isFixed[r][c] && state.playerBoard[r][c] != state.solution[r][c]) {
          emptyCells.add((r, c));
        }
      }
    }
    if (emptyCells.isEmpty) return;

    // Pick a random empty cell and fill with solution value
    final random = (emptyCells..shuffle()).first;
    final newBoard = List.generate(9, (row) => List<int>.from(state.playerBoard[row]));
    newBoard[random.$1][random.$2] = state.solution[random.$1][random.$2];
    final newConflicts = _recomputeConflicts(newBoard);

    final newState = state.copyWith(
      playerBoard: newBoard,
      hasConflict: newConflicts,
      hintsUsed: state.hintsUsed + 1,
      selectedRow: random.$1,
      selectedCol: random.$2,
    );

    if (_isComplete(newBoard, newConflicts)) {
      state = newState.copyWith(isCompleted: true);
      _handleGameFinished();
    } else {
      state = newState;
      _autoSave();
    }
  }

  void pauseGame() {
    if (state.isPaused || state.isCompleted) return;
    _timer?.cancel();
    _timer = null;
    state = state.copyWith(isPaused: true);
    _autoSave();
  }

  void resumeGame() {
    if (!state.isPaused || state.isCompleted) return;
    state = state.copyWith(isPaused: false);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isPaused && !state.isCompleted) {
        state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
      }
    });
  }

  void _handleGameFinished() {
    _timer?.cancel();
    _timer = null;

    final elapsed = state.elapsedSeconds;
    final base = state.difficulty.baseScore;
    // Score = base - (seconds played), minimum 100 to avoid negative
    final score = (base - elapsed).clamp(100, base);

    _context.audio.play(SoundEffect.win);

    _context.eventBus.fire(GameFinishedEvent(
      gameId: _context.gameId,
      score: score,
      duration: Duration(seconds: elapsed),
      finishedAt: DateTime.now(),
      result: 'win',
    ));

    // Clear save on completion
    _context.storage.clearGameState(_context.gameId);
  }

  void _autoSave() {
    _context.storage.saveGameState(_context.gameId, state.toJson());
  }

  void _dispose() {
    _timer?.cancel();
  }

  // ---- Helpers ----

  List<List<bool>> _recomputeConflicts(List<List<int>> board) {
    final conflicts = List.generate(9, (_) => List.filled(9, false));
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        final val = board[r][c];
        if (val == 0) continue;
        conflicts[r][c] = SudokuGameState.checkConflict(board, r, c, val);
      }
    }
    return conflicts;
  }

  bool _isComplete(List<List<int>> board, List<List<bool>> conflicts) {
    for (int r = 0; r < 9; r++) {
      for (int c = 0; c < 9; c++) {
        if (board[r][c] == 0) return false;
        if (conflicts[r][c]) return false;
      }
    }
    return true;
  }
}
