import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entities/continue_playing_game.dart';
import '../domain/usecases/get_continue_playing_usecase.dart';

part 'home_viewmodel.g.dart';

@riverpod
class HomeViewModel extends _$HomeViewModel {
  @override
  FutureOr<List<ContinuePlayingGame>> build() {
    return ref.watch(getContinuePlayingUseCaseProvider).call();
  }

  /// Làm mới lại danh sách game đang chơi dở
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() {
      return ref.read(getContinuePlayingUseCaseProvider).call();
    });
  }
}
