import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../games/game_sdk/game_module.dart';
import '../../games/snake/snake_game_module.dart';
import '../../games/caro/caro_game_module.dart';
import '../../games/sudoku/sudoku_game_module.dart';

final gameRegistryProvider = Provider<GameRegistry>((ref) {
  final registry = GameRegistry();
  // Đăng ký game vào hệ thống
  registry.register(SnakeGameModule());
  registry.register(CaroGameModule());
  registry.register(SudokuGameModule());
  return registry;
});

class GameRegistry {
  final Map<String, GameModule> _modules = {};

  void register(GameModule module) {
    _modules[module.gameId] = module;
  }

  GameModule? getGame(String gameId) {
    return _modules[gameId];
  }

  List<GameModule> get allGames => _modules.values.toList();
}
