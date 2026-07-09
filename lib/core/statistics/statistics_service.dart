import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../infrastructure/database/save_repository_impl.dart';
import '../event_bus/event_bus_service.dart';
import '../storage/app_database.dart';

final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final bus = ref.watch(eventBusProvider);
  final service = StatisticsService(db, bus);
  ref.onDispose(() => service.dispose());
  return service;
});

class StatisticsService {
  final AppDatabase db;
  final EventBusService eventBus;
  StreamSubscription? _subscription;

  StatisticsService(this.db, this.eventBus) {
    // Đăng ký lắng nghe sự kiện kết thúc game trên Event Bus
    _subscription = eventBus.on<GameFinishedEvent>().listen(_handleGameFinished);
  }

  void dispose() {
    _subscription?.cancel();
  }

  /// Lấy kỷ lục điểm số của game
  Future<int> getHighScore(String gameId) async {
    final query = db.select(db.statistics)..where((tbl) => tbl.gameId.equals(gameId));
    final row = await query.getSingleOrNull();
    return row?.highScore ?? 0;
  }

  /// Xử lý ghi nhận thống kê khi có sự kiện kết thúc game
  Future<void> _handleGameFinished(GameFinishedEvent event) async {
    final query = db.select(db.statistics)..where((tbl) => tbl.gameId.equals(event.gameId));
    final row = await query.getSingleOrNull();

    if (row != null) {
      final updatedHighScore = event.score > row.highScore ? event.score : row.highScore;
      
      await (db.update(db.statistics)..where((tbl) => tbl.gameId.equals(event.gameId))).write(
        StatisticsCompanion(
          highScore: Value(updatedHighScore),
          gamesPlayed: Value(row.gamesPlayed + 1),
          totalPlayTimeSeconds: Value(row.totalPlayTimeSeconds + event.duration.inSeconds),
        ),
      );
    } else {
      await db.into(db.statistics).insert(
        StatisticsCompanion.insert(
          gameId: event.gameId,
          highScore: Value(event.score),
          gamesPlayed: Value(1),
          totalPlayTimeSeconds: Value(event.duration.inSeconds),
        ),
      );
    }
  }
}
