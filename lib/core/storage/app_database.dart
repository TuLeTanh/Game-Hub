import 'package:drift/drift.dart';
import 'connection.dart';

import 'tables/game_saves.dart';
import 'tables/statistics.dart';
import 'tables/achievements.dart';
import 'tables/settings.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [GameSaves, Statistics, Achievements, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(openConnection());
  AppDatabase.forTesting(QueryExecutor connection) : super(connection);

  @override
  int get schemaVersion => 1;
}
