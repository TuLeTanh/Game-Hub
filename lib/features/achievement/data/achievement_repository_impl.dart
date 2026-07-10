import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/statistics/achievement_definition.dart';
import '../../../../core/statistics/achievement_service.dart';
import '../domain/repositories/achievement_repository.dart';

final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  final achievementService = ref.watch(achievementServiceProvider);
  return AchievementRepositoryImpl(achievementService);
});

class AchievementRepositoryImpl implements AchievementRepository {
  final AchievementService achievementService;

  AchievementRepositoryImpl(this.achievementService);

  @override
  Future<List<AchievementProgress>> getAchievementsProgress() {
    return achievementService.getAchievementsProgress();
  }
}
