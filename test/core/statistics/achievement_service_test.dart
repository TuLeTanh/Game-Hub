import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:pocket_arcade/core/storage/app_database.dart';
import 'package:pocket_arcade/core/statistics/achievement_service.dart';
import 'package:pocket_arcade/core/statistics/statistics_service.dart';
import 'package:pocket_arcade/core/event_bus/event_bus_service.dart';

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
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late EventBusService eventBus;
  late DummyRef dummyRef;
  late StatisticsService statsService;
  late AchievementService achievementService;

  final jsonContent = json.encode([
    {
      "id": "first_steps",
      "title": "Bước Chân Đầu Tiên",
      "description": "Hoàn thành ván chơi đầu tiên trên Pocket Arcade",
      "icon": "flag",
      "gameId": null,
      "condition": { "type": "total_games_played", "value": 1 }
    },
    {
      "id": "snake_first_bite",
      "title": "Miếng Cắn Đầu Tiên",
      "description": "Ăn được mồi đầu tiên trong Retro Snake",
      "icon": "apple",
      "gameId": "snake",
      "condition": { "type": "score_reached", "value": 10 }
    },
    {
      "id": "caro_first_win",
      "title": "Chiến Thắng Đầu Tay",
      "description": "Thắng ván Caro (Gomoku) đầu tiên",
      "icon": "award",
      "gameId": "caro",
      "condition": { "type": "wins_reached", "value": 1 }
    }
  ]);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    eventBus = EventBusService();
    dummyRef = DummyRef();
    statsService = StatisticsService(db, eventBus, dummyRef);
    achievementService = AchievementService(db, eventBus, dummyRef);

    // Mock asset loader for rootBundle
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMessageHandler(
      'flutter/assets',
      (ByteData? message) async {
        return ByteData.view(Uint8List.fromList(utf8.encode(jsonContent)).buffer);
      },
    );
  });

  tearDown(() async {
    statsService.dispose();
    achievementService.dispose();
    await db.close();
  });

  test('Achievement progress is calculated correctly', () async {
    final progressList = await achievementService.getAchievementsProgress();
    expect(progressList.length, equals(3));
    expect(progressList.any((p) => p.definition.id == 'first_steps'), isTrue);
    expect(progressList.every((p) => p.unlocked == false), isTrue);
  });

  test('GameFinishedEvent triggers achievement unlocks based on conditions', () async {
    // 1. Play first game (total_games_played: 1)
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 5,
      duration: const Duration(seconds: 10),
      finishedAt: DateTime.now(),
      result: 'loss',
    ));

    // Wait for the async processing to complete
    await Future.delayed(const Duration(milliseconds: 250));

    var progressList = await achievementService.getAchievementsProgress();
    
    // "Bước Chân Đầu Tiên" should be unlocked
    final firstSteps = progressList.firstWhere((p) => p.definition.id == 'first_steps');
    expect(firstSteps.unlocked, isTrue);
    expect(firstSteps.unlockedAt, isNotNull);

    // "Miếng Cắn Đầu Tiên" should remain locked (score: 5 < 10)
    final snakeFirstBite = progressList.firstWhere((p) => p.definition.id == 'snake_first_bite');
    expect(snakeFirstBite.unlocked, isFalse);

    // 2. Play second game with score >= 10 in Snake
    eventBus.fire(GameFinishedEvent(
      gameId: 'snake',
      score: 12,
      duration: const Duration(seconds: 15),
      finishedAt: DateTime.now(),
      result: 'loss',
    ));

    await Future.delayed(const Duration(milliseconds: 250));

    progressList = await achievementService.getAchievementsProgress();
    final snakeFirstBiteUpdated = progressList.firstWhere((p) => p.definition.id == 'snake_first_bite');
    expect(snakeFirstBiteUpdated.unlocked, isTrue);

    // 3. Win Caro to trigger "wins_reached"
    eventBus.fire(GameFinishedEvent(
      gameId: 'caro',
      score: 100,
      duration: const Duration(seconds: 40),
      finishedAt: DateTime.now(),
      result: 'win',
    ));

    await Future.delayed(const Duration(milliseconds: 250));

    progressList = await achievementService.getAchievementsProgress();
    final caroFirstWin = progressList.firstWhere((p) => p.definition.id == 'caro_first_win');
    expect(caroFirstWin.unlocked, isTrue);
  });
}
