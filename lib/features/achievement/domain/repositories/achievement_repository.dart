import '../../../../core/statistics/achievement_definition.dart';

abstract class AchievementRepository {
  Future<List<AchievementProgress>> getAchievementsProgress();
}
