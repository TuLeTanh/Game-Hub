import '../entities/continue_playing_game.dart';

abstract class HomeRepository {
  /// Lấy danh sách các game đang chơi dở để hiển thị ở trang chủ
  Future<List<ContinuePlayingGame>> fetchContinuePlayingGames();
}
