import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../infrastructure/database/save_repository_impl.dart';
import '../event_bus/event_bus_service.dart';
import '../storage/app_database.dart';
import '../registry/game_registry.dart';
import 'global_and_game_stats.dart';

final statisticsServiceProvider = Provider<StatisticsService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final bus = ref.watch(eventBusProvider);
  final service = StatisticsService(db, bus, ref);
  ref.onDispose(() => service.dispose());
  return service;
});

final statisticsStateProvider = StreamProvider<GlobalAndGameStats>((ref) {
  print('DEBUG: statisticsStateProvider stream starting...');
  final service = ref.watch(statisticsServiceProvider);
  final registry = ref.read(gameRegistryProvider);
  final db = service.db;

  final controller = StreamController<GlobalAndGameStats>();

  Future<void> updateStats() async {
    try {
      final stats = await service.getGlobalAndGameStats(registry);
      print('DEBUG: statisticsStateProvider stream emitting data. totalGames=${stats.totalGamesPlayed}');
      if (!controller.isClosed) {
        controller.add(stats);
      }
    } catch (e) {
      if (!controller.isClosed) {
        controller.addError(e);
      }
    }
  }

  final statsSubscription = db.select(db.statistics).watch().listen((_) => updateStats());
  final settingsSubscription = db.select(db.settings).watch().listen((_) => updateStats());

  updateStats();

  ref.onDispose(() {
    statsSubscription.cancel();
    settingsSubscription.cancel();
    controller.close();
  });

  return controller.stream;
});

class StatisticsService {
  final AppDatabase db;
  final EventBusService eventBus;
  final Ref _ref;
  StreamSubscription? _subscription;

  StatisticsService(this.db, this.eventBus, this._ref) {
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

  /// Lấy toàn bộ thông tin thống kê tổng hợp và theo từng game
  Future<GlobalAndGameStats> getGlobalAndGameStats(GameRegistry registry) async {
    final rows = await db.select(db.statistics).get();
    final Map<String, Statistic> statsMap = {
      for (final row in rows) row.gameId: row
    };

    int totalGamesPlayed = 0;
    int totalPlayTimeSeconds = 0;
    String favoriteGame = 'None';
    int maxGamesPlayed = 0;

    final List<GameStatsData> gameStatsList = [];

    for (final game in registry.allGames) {
      final dbStat = statsMap[game.gameId];
      final gamesPlayed = dbStat?.gamesPlayed ?? 0;
      final highScore = dbStat?.highScore ?? 0;
      final playTime = dbStat?.totalPlayTimeSeconds ?? 0;

      totalGamesPlayed += gamesPlayed;
      totalPlayTimeSeconds += playTime;

      if (gamesPlayed > maxGamesPlayed) {
        maxGamesPlayed = gamesPlayed;
        favoriteGame = game.displayName;
      }

      // Map game icon
      String icon = 'sports_esports';
      if (game.gameId == 'caro') {
        icon = 'grid_on'; // matching existing Icons
      }

      gameStatsList.add(GameStatsData(
        gameId: game.gameId,
        displayName: game.displayName,
        icon: icon,
        highScore: highScore,
        gamesPlayed: gamesPlayed,
        totalPlayTimeSeconds: playTime,
      ));
    }

    final currentStreakStr = await _getSetting('statistics_current_streak');
    final longestStreakStr = await _getSetting('statistics_longest_streak');
    final currentStreak = int.tryParse(currentStreakStr ?? '') ?? 0;
    final longestStreak = int.tryParse(longestStreakStr ?? '') ?? 0;

    return GlobalAndGameStats(
      totalGamesPlayed: totalGamesPlayed,
      totalPlayTimeSeconds: totalPlayTimeSeconds,
      favoriteGame: favoriteGame,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      gameStats: gameStatsList,
    );
  }

  /// Xử lý ghi nhận thống kê khi có sự kiện kết thúc game
  Future<void> _handleGameFinished(GameFinishedEvent event) async {
    print('DEBUG: StatisticsService received GameFinishedEvent. gameId: ${event.gameId}, score: ${event.score}, duration: ${event.duration}');
    final query = db.select(db.statistics)..where((tbl) => tbl.gameId.equals(event.gameId));
    final row = await query.getSingleOrNull();

    if (row != null) {
      final updatedHighScore = event.score > row.highScore ? event.score : row.highScore;
      print('DEBUG: Statistics table updating for ${event.gameId}. Old gamesPlayed: ${row.gamesPlayed}, totalPlayTime: ${row.totalPlayTimeSeconds}. New highscore: $updatedHighScore');
      await (db.update(db.statistics)..where((tbl) => tbl.gameId.equals(event.gameId))).write(
        StatisticsCompanion(
          highScore: Value(updatedHighScore),
          gamesPlayed: Value(row.gamesPlayed + 1),
          totalPlayTimeSeconds: Value(row.totalPlayTimeSeconds + event.duration.inSeconds),
        ),
      );
      print('DEBUG: Statistics table updated for ${event.gameId}.');
    } else {
      print('DEBUG: Statistics table inserting new row for ${event.gameId}. Highscore: ${event.score}');
      await db.into(db.statistics).insert(
        StatisticsCompanion.insert(
          gameId: event.gameId,
          highScore: Value(event.score),
          gamesPlayed: const Value(1),
          totalPlayTimeSeconds: Value(event.duration.inSeconds),
        ),
      );
      print('DEBUG: Statistics table inserted new row for ${event.gameId}.');
    }

    // Cập nhật streak ngày chơi liên tiếp
    await _updateStreak(event.finishedAt);

    // Cập nhật số trận thắng (wins) nếu thắng
    if (event.result == 'win') {
      final winsKey = 'statistics_wins_${event.gameId}';
      final currentWinsStr = await _getSetting(winsKey);
      final currentWins = int.tryParse(currentWinsStr ?? '') ?? 0;
      await _setSetting(winsKey, (currentWins + 1).toString());
      print('DEBUG: Wins updated for ${event.gameId}. New total wins: ${currentWins + 1}');
    }
  }

  Future<void> _updateStreak(DateTime finishedAt) async {
    final todayStr = _formatDate(finishedAt);
    final lastPlayedStr = await _getSetting('statistics_last_played_date');
    final currentStreakStr = await _getSetting('statistics_current_streak');
    final longestStreakStr = await _getSetting('statistics_longest_streak');

    int currentStreak = int.tryParse(currentStreakStr ?? '') ?? 0;
    int longestStreak = int.tryParse(longestStreakStr ?? '') ?? 0;

    if (lastPlayedStr == null) {
      // First time playing
      currentStreak = 1;
      longestStreak = 1;
      await _setSetting('statistics_last_played_date', todayStr);
      await _setSetting('statistics_current_streak', '1');
      await _setSetting('statistics_longest_streak', '1');
    } else if (lastPlayedStr == todayStr) {
      // Already played today, streak remains unchanged
    } else {
      final lastPlayedDate = DateTime.tryParse(lastPlayedStr);
      if (lastPlayedDate != null) {
        final todayMidnight = DateTime(finishedAt.year, finishedAt.month, finishedAt.day);
        final lastPlayedMidnight = DateTime(lastPlayedDate.year, lastPlayedDate.month, lastPlayedDate.day);
        final dayDiff = todayMidnight.difference(lastPlayedMidnight).inDays;

        if (dayDiff == 1) {
          // Play on consecutive day
          currentStreak += 1;
          if (currentStreak > longestStreak) {
            longestStreak = currentStreak;
          }
        } else if (dayDiff > 1) {
          // Streak broken
          currentStreak = 1;
        }

        await _setSetting('statistics_last_played_date', todayStr);
        await _setSetting('statistics_current_streak', currentStreak.toString());
        await _setSetting('statistics_longest_streak', longestStreak.toString());
      }
    }
  }

  String _formatDate(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  Future<String?> _getSetting(String key) async {
    try {
      final row = await (db.select(db.settings)..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
      return row?.value;
    } catch (e) {
      return null;
    }
  }

  Future<void> _setSetting(String key, String value) async {
    try {
      await db.into(db.settings).insertOnConflictUpdate(
        SettingsCompanion.insert(key: key, value: value),
      );
    } catch (e) {
      // ignore
    }
  }
}
