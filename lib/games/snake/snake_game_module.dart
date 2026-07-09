import 'package:flutter/material.dart';

import '../game_sdk/game_context.dart';
import '../game_sdk/game_module.dart';
import 'presentation/snake_game_screen.dart';

class SnakeGameModule implements GameModule {
  @override
  String get gameId => 'snake';

  @override
  String get displayName => 'Retro Snake';

  @override
  Widget buildGameView(GameContext context) {
    return SnakeGameScreen(context: context);
  }

  @override
  void onFinish(GameResult result) {
    // Logic phụ bổ sung khi kết thúc game (nếu có)
  }
}
