import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/library_repository_impl.dart';
import '../entities/library_game.dart';
import '../repositories/library_repository.dart';

final getLibraryGamesUseCaseProvider = Provider<GetLibraryGamesUseCase>((ref) {
  final repo = ref.watch(libraryRepositoryProvider);
  return GetLibraryGamesUseCase(repo);
});

class GetLibraryGamesUseCase {
  final LibraryRepository repository;

  GetLibraryGamesUseCase(this.repository);

  Future<List<LibraryGame>> call() {
    return repository.fetchLibraryGames();
  }

  Future<void> toggleFavorite(String gameId) {
    return repository.toggleFavorite(gameId);
  }
}
