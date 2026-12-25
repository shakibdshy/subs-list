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

  BoolColumn get notificationRequestAttempted =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(
  name: 'idx_subscriptions_next_renewal_date',
  columns: {#nextRenewalDate},
)
@TableIndex(name: 'idx_subscriptions_status', columns: {#status})
@DataClassName('SubscriptionRow')
class Subscriptions extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  IntColumn get priceMinor => integer()();

  IntColumn get cycleCount => integer()();

  TextColumn get cycleUnit => text()();

  TextColumn get anchorDate => text()();

  TextColumn get nextRenewalDate => text().nullable()();

  TextColumn get category => text().nullable()();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  IntColumn get reminderDaysBefore =>
      integer().withDefault(const Constant(3))();

  TextColumn get status => text().withDefault(const Constant('active'))();

  TextColumn get notes => text().nullable()();

  IntColumn get notificationId => integer().unique()();

  IntColumn get createdAt => integer()();

  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [AppSettings, Subscriptions])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
    },
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.createTable(subscriptions);
        await migrator.createIndex(idxSubscriptionsNextRenewalDate);
        await migrator.createIndex(idxSubscriptionsStatus);
      }
      if (from < 3) {
        await migrator.addColumn(
          appSettings,
          appSettings.notificationRequestAttempted,
        );
        await customStatement(
          'UPDATE app_settings SET notification_request_attempted = '
          'notification_rationale_shown WHERE notification_rationale_shown = 1',
        );
      }
    },
  );
}
