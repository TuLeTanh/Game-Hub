import 'package:flutter/material.dart';

import '../game_sdk/game_context.dart';
import '../game_sdk/game_module.dart';
import 'presentation/sudoku_game_screen.dart';

class SudokuGameModule implements GameModule {
  @override
  String get gameId => 'sudoku';

  @override
  String get displayName => 'Sudoku';

  @override
  Widget buildGameView(GameContext context) {
    return SudokuGameScreen(context: context);
  }

  @override
  void onFinish(GameResult result) {
    // Logic phu bo sung khi ket thuc game (neu co)
  }
}
