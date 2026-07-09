import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/home_repository_impl.dart';
import '../entities/continue_playing_game.dart';
import '../repositories/home_repository.dart';

final getContinuePlayingUseCaseProvider = Provider<GetContinuePlayingUseCase>((ref) {
  final repo = ref.watch(homeRepositoryProvider);
  return GetContinuePlayingUseCase(repo);
});

class GetContinuePlayingUseCase {
  final HomeRepository repository;
  
  GetContinuePlayingUseCase(this.repository);

  Future<List<ContinuePlayingGame>> call() {
    return repository.fetchContinuePlayingGames();
  }
}
