import 'package:flutter/material.dart';
import 'game_context.dart';

abstract class GameModule {
  String get gameId;
  String get displayName;

  Widget buildGameView(GameContext context);

  void onFinish(GameResult result);
}

class GameResult {
  final int score;
  final Duration duration;

  const GameResult({
    required this.score,
    required this.duration,
  });
}
