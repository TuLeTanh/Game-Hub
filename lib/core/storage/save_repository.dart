import 'dart:async';

class GameSaveRecord {
  final String gameId;
  final Map<String, dynamic> state;
  final DateTime updatedAt;

  const GameSaveRecord({
    required this.gameId,
    required this.state,
    required this.updatedAt,
  });
}

abstract class SaveRepository {
  /// Lưu trạng thái game (Auto Save)
  Future<void> saveGameState(String gameId, Map<String, dynamic> state);
  
  /// Đọc trạng thái game đã lưu gần nhất
  Future<GameSaveRecord?> loadGameState(String gameId);
  
  /// Xoá trạng thái game (ví dụ khi game kết thúc)
  Future<void> clearGameState(String gameId);
  
  /// Lấy danh sách các game chơi dở gần đây nhất cho màn Home
  Future<List<GameSaveRecord>> fetchRecentStates(int limit);
}
