import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../domain/entities/library_game.dart';
import '../domain/usecases/get_library_games_usecase.dart';

part 'library_viewmodel.g.dart';

@riverpod
class LibraryViewModel extends _$LibraryViewModel {
  @override
  FutureOr<List<LibraryGame>> build() {
    return ref.watch(getLibraryGamesUseCaseProvider).call();
  }

  /// Thay đổi trạng thái yêu thích của game
  Future<void> toggleFavorite(String gameId) async {
    await ref.read(getLibraryGamesUseCaseProvider).toggleFavorite(gameId);
    
    // Nạp lại trạng thái mới nhất
    state = await AsyncValue.guard(() {
      return ref.read(getLibraryGamesUseCaseProvider).call();
    });
  }
}
