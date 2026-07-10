import 'dart:async';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';

import '../../app/router.dart' show rootNavigatorKey;
import '../../infrastructure/database/save_repository_impl.dart';
import '../event_bus/event_bus_service.dart';
import '../storage/app_database.dart';
import 'achievement_definition.dart';

final achievementServiceProvider = Provider<AchievementService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final bus = ref.watch(eventBusProvider);
  final service = AchievementService(db, bus, ref);
  ref.onDispose(() => service.dispose());
  return service;
});

final achievementsStateProvider = StreamProvider<List<AchievementProgress>>((ref) {
  print('DEBUG: achievementsStateProvider stream starting...');
  final service = ref.watch(achievementServiceProvider);
  final db = service.db;

  final controller = StreamController<List<AchievementProgress>>();

  Future<void> updateProgress() async {
    try {
      final progress = await service.getAchievementsProgress();
      print('DEBUG: achievementsStateProvider stream emitting data. unlockedCount=${progress.where((p) => p.unlocked).length}');
      if (!controller.isClosed) {
        controller.add(progress);
      }
    } catch (e) {
      if (!controller.isClosed) {
        controller.addError(e);
      }
    }
  }

  // Watch achievements, statistics, and settings tables
  final achSub = db.select(db.achievements).watch().listen((_) => updateProgress());
  final statsSub = db.select(db.statistics).watch().listen((_) => updateProgress());
  final settingsSub = db.select(db.settings).watch().listen((_) => updateProgress());

  updateProgress();

  ref.onDispose(() {
    achSub.cancel();
    statsSub.cancel();
    settingsSub.cancel();
    controller.close();
  });

  return controller.stream;
});

class AchievementService {
  final AppDatabase db;
  final EventBusService eventBus;
  final Ref _ref;
  StreamSubscription? _subscription;
  List<AchievementDefinition>? _definitions;

  AchievementService(this.db, this.eventBus, this._ref) {
    _subscription = eventBus.on<GameFinishedEvent>().listen(_handleGameFinished);
  }

  void dispose() {
    _subscription?.cancel();
  }

  Future<List<AchievementDefinition>> getDefinitions() async {
    if (_definitions != null) return _definitions!;
    try {
      final jsonStr = await rootBundle.loadString('assets/achievements.json');
      final List<dynamic> list = json.decode(jsonStr);
      _definitions = list.map((item) => AchievementDefinition.fromJson(item)).toList();
    } catch (e) {
      debugPrint('ERROR loading achievements definition: $e');
      _definitions = [];
    }
    return _definitions!;
  }

  Future<List<AchievementProgress>> getAchievementsProgress() async {
    final defs = await getDefinitions();
    final unlockedRows = await db.select(db.achievements).get();
    final Map<String, Achievement> unlockedMap = {
      for (final row in unlockedRows) row.achievementId: row
    };

    return defs.map((definition) {
      final unlockedRow = unlockedMap[definition.id];
      final unlocked = unlockedRow?.unlocked ?? false;
      return AchievementProgress(
        definition: definition,
        unlocked: unlocked,
        unlockedAt: unlockedRow?.unlockedAt,
      );
    }).toList();
  }

  Future<void> _handleGameFinished(GameFinishedEvent event) async {
    // Đợi một khoảng ngắn để StatisticsService cập nhật DB trước
    await Future.delayed(const Duration(milliseconds: 100));

    final defs = await getDefinitions();
    final unlockedRows = await db.select(db.achievements).get();
    final Set<String> unlockedIds = unlockedRows.map((r) => r.achievementId).toSet();

    // Nạp statistics để kiểm tra điều kiện
    final statsRows = await db.select(db.statistics).get();
    final Map<String, Statistic> statsMap = {
      for (final row in statsRows) row.gameId: row
    };

    int totalGamesPlayed = 0;
    int totalPlayTimeSeconds = 0;
    int uniqueGamesPlayed = 0;
    for (final row in statsRows) {
      totalGamesPlayed += row.gamesPlayed;
      totalPlayTimeSeconds += row.totalPlayTimeSeconds;
      if (row.gamesPlayed > 0) {
        uniqueGamesPlayed += 1;
      }
    }

    final streakStr = await _getSetting('statistics_current_streak');
    final streakDays = int.tryParse(streakStr ?? '') ?? 0;

    for (final def in defs) {
      if (unlockedIds.contains(def.id)) continue;

      bool shouldUnlock = false;
      final condType = def.condition.type;
      final condValue = def.condition.value;

      switch (condType) {
        case 'total_games_played':
          if (totalGamesPlayed >= condValue) shouldUnlock = true;
          break;
        case 'unique_games_played':
          if (uniqueGamesPlayed >= condValue) shouldUnlock = true;
          break;
        case 'total_play_time_seconds':
          if (totalPlayTimeSeconds >= condValue) shouldUnlock = true;
          break;
        case 'streak_days':
          if (streakDays >= condValue) shouldUnlock = true;
          break;
        case 'score_reached':
          if (def.gameId == event.gameId) {
            final gameStats = statsMap[event.gameId];
            final highScore = gameStats?.highScore ?? 0;
            final maxScore = event.score > highScore ? event.score : highScore;
            if (maxScore >= condValue) shouldUnlock = true;
          }
          break;
        case 'games_played':
          if (def.gameId != null) {
            final gameStats = statsMap[def.gameId];
            final gamesPlayed = gameStats?.gamesPlayed ?? 0;
            if (gamesPlayed >= condValue) shouldUnlock = true;
          }
          break;
        case 'wins_reached':
          if (def.gameId != null) {
            final winsKey = 'statistics_wins_${def.gameId}';
            final winsStr = await _getSetting(winsKey);
            final wins = int.tryParse(winsStr ?? '') ?? 0;
            if (wins >= condValue) shouldUnlock = true;
          }
          break;
      }

      if (shouldUnlock) {
        await _unlockAchievement(def);
      }
    }
  }

  Future<void> _unlockAchievement(AchievementDefinition def) async {
    try {
      await db.into(db.achievements).insertOnConflictUpdate(
        AchievementsCompanion.insert(
          achievementId: def.id,
          unlocked: const Value(true),
          unlockedAt: Value(DateTime.now()),
        ),
      );

      print('DEBUG: Achievement unlocked! id: ${def.id}, title: ${def.title}');

      // Hiển thị toast Snackbar
      _showToast(def.title);
    } catch (e) {
      debugPrint('ERROR unlocking achievement ${def.id}: $e');
    }
  }

  void _showToast(String title) {
    try {
      final context = rootNavigatorKey.currentContext;
      if (context != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Đã mở khoá: $title',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            backgroundColor: Colors.indigoAccent,
          ),
        );
      }
    } catch (e) {
      debugPrint('ERROR showing SnackBar toast: $e');
    }
  }

  Future<String?> _getSetting(String key) async {
    try {
      final row = await (db.select(db.settings)..where((tbl) => tbl.key.equals(key))).getSingleOrNull();
      return row?.value;
    } catch (e) {
      return null;
    }
  }
}
