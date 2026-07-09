import 'package:drift/drift.dart';

class Statistics extends Table {
  TextColumn get gameId => text()();
  IntColumn get highScore => integer().withDefault(const Constant(0))();
  IntColumn get gamesPlayed => integer().withDefault(const Constant(0))();
  IntColumn get totalPlayTimeSeconds => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {gameId};
}
