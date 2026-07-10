import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_repository.dart';
import '../../../infrastructure/database/save_repository_impl.dart';
import '../../home/domain/entities/continue_playing_game.dart';
import '../../home/domain/repositories/home_repository.dart';

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  final saveRepo = ref.watch(saveRepositoryProvider);
  return HomeRepositoryImpl(saveRepo);
});

class HomeRepositoryImpl implements HomeRepository {
  final SaveRepository saveRepository;

  // Metadata tĩnh để nạp thông tin hiển thị (Tên và Icon)
  final Map<String, (String, String)> _gameMetadata = const {
    'snake': ('Retro Snake', 'gamecontroller'),
    'caro': ('Caro (Gomoku)', 'grid'),
    'sudoku': ('Sudoku', 'grid_on'),
  };

  HomeRepositoryImpl(this.saveRepository);

  @override
  Future<List<ContinuePlayingGame>> fetchContinuePlayingGames() async {
    final saves = await saveRepository.fetchRecentStates(3);
    
    return saves.map((record) {
      final meta = _gameMetadata[record.gameId] ?? (record.gameId, 'gamecontroller');
      final score = record.state['score'] as int? ?? record.state['moveCount'] as int? ?? 0;
      
      return ContinuePlayingGame(
        id: record.gameId,
        name: meta.$1,
        icon: meta.$2,
        score: score,
        lastPlayed: record.updatedAt,
      );
    }).toList();
  }
}
