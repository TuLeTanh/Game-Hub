import 'package:flutter/material.dart';

import '../game_sdk/game_context.dart';
import '../game_sdk/game_module.dart';
import 'presentation/caro_game_screen.dart';

class CaroGameModule implements GameModule {
  @override
  String get gameId => 'caro';

  @override
  String get displayName => 'Caro (Gomoku)';

  @override
  Widget buildGameView(GameContext context) {
    return CaroGameScreen(context: context);
  }

  @override
  void onFinish(GameResult result) {
    // Logic phụ khi kết thúc ván cờ (nếu có)
  }
}
