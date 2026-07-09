import 'package:drift/drift.dart';

class GameSaves extends Table {
  TextColumn get gameId => text()();
  TextColumn get stateJson => text()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {gameId};
}
