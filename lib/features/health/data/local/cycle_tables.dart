import 'package:drift/drift.dart';

@DataClassName('CycleConfiguration')
class CycleConfigurations extends Table {
  IntColumn get id => integer()();
  BoolColumn get enabled => boolean()();
  BoolColumn get protected => boolean().withDefault(const Constant(false))();
  IntColumn get usualCycleDays => integer()();
  IntColumn get usualPeriodDays => integer()();
  BoolColumn get contraceptive =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('CyclePeriod')
class CyclePeriods extends Table {
  TextColumn get startDay => text()();
  TextColumn get endDay => text().nullable()();

  @override
  Set<Column> get primaryKey => {startDay};
}

@DataClassName('CycleDailyRecord')
class CycleDailyRecords extends Table {
  TextColumn get day => text()();
  TextColumn get flow => text().nullable()();
  TextColumn get symptoms => text().nullable()();
  TextColumn get mood => text().nullable()();
  BoolColumn get contraceptiveTaken =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {day};
}

@DataClassName('CycleReminderEntry')
class CycleReminderEntries extends Table {
  TextColumn get purpose => text()();
  TextColumn get opaqueId => text().unique()();
  IntColumn get minute => integer()();
  TextColumn get message => text()();

  @override
  Set<Column> get primaryKey => {purpose};
}
