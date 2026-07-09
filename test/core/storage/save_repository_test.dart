import 'package:flutter_test/flutter_test.dart';
import 'package:drift/native.dart';
import 'package:pocket_arcade/core/storage/app_database.dart';
import 'package:pocket_arcade/infrastructure/database/save_repository_impl.dart';

void main() {
  late AppDatabase db;
  late SaveRepositoryImpl repository;

  setUp(() {
    // Khởi chạy in-memory database để test cô lập không ghi file
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = SaveRepositoryImpl(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('Save and load game state successfully', () async {
    const gameId = 'snake';
    final state = {'score': 120, 'position': '5,5'};

    await repository.saveGameState(gameId, state);

    final record = await repository.loadGameState(gameId);
    expect(record, isNotNull);
    expect(record!.gameId, equals(gameId));
    expect(record.state['score'], equals(120));
    expect(record.state['position'], equals('5,5'));
  });

  test('Clear game state successfully deletes record', () async {
    const gameId = 'caro';
    final state = {'turn': 'X'};

    await repository.saveGameState(gameId, state);
    await repository.clearGameState(gameId);

    final record = await repository.loadGameState(gameId);
    expect(record, isNull);
  });

  test('Fetch recent states returns in desc order by date', () async {
    await repository.saveGameState('game1', {'score': 10});
    await Future.delayed(const Duration(milliseconds: 100));
    await repository.saveGameState('game2', {'score': 20});

    final records = await repository.fetchRecentStates(2);
    expect(records.length, equals(2));
    expect(records[0].gameId, equals('game2')); // Mới nhất lên đầu
    expect(records[1].gameId, equals('game1'));
  });
}
