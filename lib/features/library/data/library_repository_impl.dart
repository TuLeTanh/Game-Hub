import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../library/domain/entities/library_game.dart';
import '../../library/domain/repositories/library_repository.dart';

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return LibraryRepositoryImpl();
});

class LibraryRepositoryImpl implements LibraryRepository {
  // Trạng thái lưu tạm thời các game yêu thích
  final Set<String> _favorites = {};

  @override
  Future<List<LibraryGame>> fetchLibraryGames() async {
    // Trả về chính xác 2 game theo đặc tả PRD: Snake (Installed), Caro (Coming Soon)
    final snake = LibraryGame(
      id: 'snake',
      name: 'Retro Snake',
      icon: 'gamecontroller',
      category: 'Arcade',
      publishState: GamePublishState.installed,
      isFavorite: _favorites.contains('snake'),
    );

    final caro = LibraryGame(
      id: 'caro',
      name: 'Caro (Gomoku)',
      icon: 'grid',
      category: 'Board Game',
      publishState: GamePublishState.installed,
      isFavorite: _favorites.contains('caro'),
    );

    final sudoku = LibraryGame(
      id: 'sudoku',
      name: 'Sudoku',
      icon: 'grid_on',
      category: 'Puzzle',
      publishState: GamePublishState.installed,
      isFavorite: _favorites.contains('sudoku'),
    );

    return [snake, caro, sudoku];
  }

  @override
  Future<void> toggleFavorite(String gameId) async {
    if (_favorites.contains(gameId)) {
      _favorites.remove(gameId);
    } else {
      _favorites.add(gameId);
    }
  }
}
