import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/app_database.dart';
import '../../core/storage/save_repository.dart';

// Đăng ký Providers của Riverpod cho Cửa dữ liệu Database và Repository
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final saveRepositoryProvider = Provider<SaveRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return SaveRepositoryImpl(db);
});

class SaveRepositoryImpl implements SaveRepository {
  final AppDatabase db;
  SaveRepositoryImpl(this.db);

  @override
  Future<void> saveGameState(String gameId, Map<String, dynamic> state) async {
    // Sử dụng drift generated companion class để thêm hoặc cập nhật trạng thái chơi game
    await db.into(db.gameSaves).insertOnConflictUpdate(
      GameSavesCompanion.insert(
        gameId: gameId,
        stateJson: jsonEncode(state),
        updatedAt: DateTime.now(),
      ),
    );
  }

  @override
  Future<GameSaveRecord?> loadGameState(String gameId) async {
    final query = db.select(db.gameSaves)..where((tbl) => tbl.gameId.equals(gameId));
    final row = await query.getSingleOrNull();
    
    if (row == null) return null;
    
    return GameSaveRecord(
      gameId: row.gameId,
      state: jsonDecode(row.stateJson) as Map<String, dynamic>,
      updatedAt: row.updatedAt,
    );
  }

  @override
  Future<void> clearGameState(String gameId) async {
    final query = db.delete(db.gameSaves)..where((tbl) => tbl.gameId.equals(gameId));
    await query.go();
  }

  @override
  Future<List<GameSaveRecord>> fetchRecentStates(int limit) async {
    final query = db.select(db.gameSaves)
      ..orderBy([(tbl) => OrderingTerm(expression: tbl.updatedAt, mode: OrderingMode.desc)])
      ..limit(limit);
    final rows = await query.get();
    
    return rows.map((row) {
      return GameSaveRecord(
        gameId: row.gameId,
        state: jsonDecode(row.stateJson) as Map<String, dynamic>,
        updatedAt: row.updatedAt,
      );
    }).toList();
  }
}
