import 'package:drift/drift.dart';

class Achievements extends Table {
  TextColumn get achievementId => text()();
  BoolColumn get unlocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {achievementId};
}
