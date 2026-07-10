import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/statistics/global_and_game_stats.dart';
import '../../../../core/statistics/statistics_service.dart';

part 'statistics_viewmodel.g.dart';

@riverpod
class StatisticsViewModel extends _$StatisticsViewModel {
  @override
  FutureOr<GlobalAndGameStats> build() {
    return ref.watch(statisticsStateProvider.future);
  }
}
