import '../../../../core/statistics/global_and_game_stats.dart';

abstract class StatisticsRepository {
  Future<GlobalAndGameStats> getGlobalAndGameStats();
}
