import '../entities/library_game.dart';

abstract class LibraryRepository {
  /// Lấy danh sách tất cả game trong hệ thống
  Future<List<LibraryGame>> fetchLibraryGames();
  
  /// Đánh dấu hoặc hủy đánh dấu yêu thích game
  Future<void> toggleFavorite(String gameId);
}
