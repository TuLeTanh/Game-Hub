import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:pocket_arcade/core/storage/app_database.dart';
import 'package:pocket_arcade/core/statistics/statistics_service.dart';
import 'package:pocket_arcade/core/event_bus/event_bus_service.dart';
import 'package:pocket_arcade/core/registry/game_registry.dart';
import 'package:pocket_arcade/games/snake/snake_game_module.dart';
import 'package:pocket_arcade/games/caro/caro_game_module.dart';

class DummyRef implements Ref {
  final List<ProviderOrFamily> invalidated = [];

  @override
  void invalidate(ProviderOrFamily provider) {
    invalidated.add(provider);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    return null;
  }
}

void main() {
  late AppDatabase db;
  late EventBusService eventBus;
  late DummyRef dummyRef;
  late StatisticsService service;
  late GameRegistry registry;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    eventBus = EventBusService();
    dummyRef = DummyRef();
    service = StatisticsService(db, eventBus, dummyRef);
    registry = GameRegistry()
      ..register(SnakeGameModule())
      ..register(CaroGameModule());
  });

  tearDown(() async {
    service.dispose();
    await db.close();
  });

  test('GameFinishedEvent updates database statistics', () async {
    final finishedTime = DateTime(2026, 7, 10, 12, 0);
    
    // Fire game finished event
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 15,
      duration: const Duration(seconds: 45),
      finishedAt: finishedTime,
    ));

    // Wait a brief moment for the event listener async execution
    await Future.delayed(const Duration(milliseconds: 100));

    final stats = await service.getGlobalAndGameStats(registry);
    
    expect(stats.totalGamesPlayed, equals(1));
    expect(stats.totalPlayTimeSeconds, equals(45));
    expect(stats.favoriteGame, equals('Retro Snake'));
    expect(stats.gameStats.length, equals(2));
    
    final snakeStats = stats.gameStats.firstWhere((s) => s.gameId == 'snake');
    expect(snakeStats.gamesPlayed, equals(1));
    expect(snakeStats.highScore, equals(15));
    expect(snakeStats.totalPlayTimeSeconds, equals(45));
  });

  test('Streak increments on consecutive days and resets when broken', () async {
    // Day 1
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 10,
      duration: const Duration(seconds: 10),
      finishedAt: DateTime(2026, 7, 10, 10, 0),
    ));
    await Future.delayed(const Duration(milliseconds: 50));

    var stats = await service.getGlobalAndGameStats(registry);
    expect(stats.currentStreak, equals(1));
    expect(stats.longestStreak, equals(1));

    // Same Day play does not increment streak
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 12,
      duration: const Duration(seconds: 10),
      finishedAt: DateTime(2026, 7, 10, 15, 0),
    ));
    await Future.delayed(const Duration(milliseconds: 50));

    stats = await service.getGlobalAndGameStats(registry);
    expect(stats.currentStreak, equals(1));
    expect(stats.longestStreak, equals(1));

    // Day 2 (Consecutive play)
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 20,
      duration: const Duration(seconds: 10),
      finishedAt: DateTime(2026, 7, 11, 9, 0),
    ));
    await Future.delayed(const Duration(milliseconds: 50));

    stats = await service.getGlobalAndGameStats(registry);
    expect(stats.currentStreak, equals(2));
    expect(stats.longestStreak, equals(2));

    // Day 4 (Streak broken, gap of 2 days)
    eventBus.fire(GameFinishedEvent(
      gameId: 'caro',
      score: 1,
      duration: const Duration(seconds: 10),
      finishedAt: DateTime(2026, 7, 13, 14, 0),
    ));
    await Future.delayed(const Duration(milliseconds: 50));

    stats = await service.getGlobalAndGameStats(registry);
    expect(stats.currentStreak, equals(1));
    expect(stats.longestStreak, equals(2)); // Best streak is preserved
  });
}
