import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/registry/game_registry.dart';
import '../../../../core/statistics/global_and_game_stats.dart';
import '../../../../core/statistics/statistics_service.dart';
import '../domain/repositories/statistics_repository.dart';

final statisticsRepositoryProvider = Provider<StatisticsRepository>((ref) {
  final statisticsService = ref.watch(statisticsServiceProvider);
  final gameRegistry = ref.watch(gameRegistryProvider);
  return StatisticsRepositoryImpl(statisticsService, gameRegistry);
});

class StatisticsRepositoryImpl implements StatisticsRepository {
  final StatisticsService statisticsService;
  final GameRegistry gameRegistry;

  StatisticsRepositoryImpl(this.statisticsService, this.gameRegistry);

  @override
  Future<GlobalAndGameStats> getGlobalAndGameStats() {
    return statisticsService.getGlobalAndGameStats(gameRegistry);
  }
}
