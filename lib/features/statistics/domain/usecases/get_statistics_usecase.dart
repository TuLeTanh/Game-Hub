import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/statistics/global_and_game_stats.dart';
import '../../data/statistics_repository_impl.dart';
import '../repositories/statistics_repository.dart';

final getStatisticsUseCaseProvider = Provider<GetStatisticsUseCase>((ref) {
  final repository = ref.watch(statisticsRepositoryProvider);
  return GetStatisticsUseCase(repository);
});

class GetStatisticsUseCase {
  final StatisticsRepository repository;

  GetStatisticsUseCase(this.repository);

  Future<GlobalAndGameStats> call() {
    return repository.getGlobalAndGameStats();
  }
}
