import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/statistics/achievement_definition.dart';
import '../../../../core/statistics/achievement_service.dart';

part 'achievement_viewmodel.g.dart';

@riverpod
class AchievementViewModel extends _$AchievementViewModel {
  @override
  FutureOr<List<AchievementProgress>> build() {
    return ref.watch(achievementsStateProvider.future);
  }
}
