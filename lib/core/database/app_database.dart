import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get baseCurrencyCode => text()();

  IntColumn get defaultReminderDays =>
      integer().withDefault(const Constant(3))();

  TextColumn get themeMode => text().withDefault(const Constant('system'))();

  BoolColumn get onboardingComplete =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get showNotificationDetails =>
      boolean().withDefault(const Constant(true))();

  BoolColumn get notificationRationaleShown =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [AppSettings])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
