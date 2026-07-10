import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/statistics/achievement_definition.dart';
import '../../data/achievement_repository_impl.dart';
import '../repositories/achievement_repository.dart';

final getAchievementsUseCaseProvider = Provider<GetAchievementsUseCase>((ref) {
  final repository = ref.watch(achievementRepositoryProvider);
  return GetAchievementsUseCase(repository);
});

class GetAchievementsUseCase {
  final AchievementRepository repository;

  GetAchievementsUseCase(this.repository);

  Future<List<AchievementProgress>> call() {
    return repository.getAchievementsProgress();
  }
}
