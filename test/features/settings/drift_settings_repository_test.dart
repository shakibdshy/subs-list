import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/features/settings/data/drift_settings_repository.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';

void main() {
  late AppDatabase database;
  late DriftSettingsRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSettingsRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('loadOrCreate stores documented defaults with the locale currency', () async {
    final settings = await repository.loadOrCreate(
      defaultBaseCurrencyCode: 'EUR',
    );

    expect(settings.baseCurrencyCode, 'EUR');
    expect(settings.defaultReminderDays, 3);
    expect(settings.themePreference, ThemePreference.system);
    expect(settings.onboardingComplete, isFalse);
    expect(settings.showNotificationDetails, isTrue);
    expect(settings.notificationRationaleShown, isFalse);
    expect(settings.notificationRequestAttempted, isFalse);
  });

  test('loadOrCreate leaves existing settings untouched', () async {
    final initial = await repository.loadOrCreate(
      defaultBaseCurrencyCode: 'EUR',
    );
    await repository.save(
      initial.copyWith(
        baseCurrencyCode: 'GBP',
        defaultReminderDays: 7,
        themePreference: ThemePreference.dark,
        onboardingComplete: true,
        showNotificationDetails: false,
        notificationRationaleShown: true,
        notificationRequestAttempted: true,
      ),
    );

    final reloaded = await repository.loadOrCreate(
      defaultBaseCurrencyCode: 'JPY',
    );

    expect(reloaded.baseCurrencyCode, 'GBP');
    expect(reloaded.defaultReminderDays, 7);
    expect(reloaded.themePreference, ThemePreference.dark);
    expect(reloaded.onboardingComplete, isTrue);
    expect(reloaded.showNotificationDetails, isFalse);
    expect(reloaded.notificationRationaleShown, isTrue);
    expect(reloaded.notificationRequestAttempted, isTrue);
  });

  test('migration from v2 backfills notification request attempted', () async {
    final migrated = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDatabase) {
          rawDatabase.execute('''
            CREATE TABLE app_settings (
              id INTEGER NOT NULL DEFAULT 1,
              base_currency_code TEXT NOT NULL,
              default_reminder_days INTEGER NOT NULL DEFAULT 3,
              theme_mode TEXT NOT NULL DEFAULT 'system',
              onboarding_complete INTEGER NOT NULL DEFAULT 0,
              show_notification_details INTEGER NOT NULL DEFAULT 1,
              notification_rationale_shown INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (id)
            )
          ''');
          rawDatabase.execute(
            "INSERT INTO app_settings (id, base_currency_code, "
            "notification_rationale_shown) VALUES (1, 'USD', 1)",
          );
          rawDatabase.execute('PRAGMA user_version = 2');
        },
      ),
    );
    addTearDown(migrated.close);

    final settings = await DriftSettingsRepository(migrated).loadOrCreate(
      defaultBaseCurrencyCode: 'USD',
    );

    expect(settings.notificationRationaleShown, isTrue);
    expect(settings.notificationRequestAttempted, isTrue);
    expect(settings.showNotificationDetails, isTrue);
  });

  test('watchSettings emits persisted changes', () async {
    final initial = await repository.loadOrCreate(
      defaultBaseCurrencyCode: 'USD',
    );
    final values = <AppSettings>[];
    final subscription = repository.watchSettings().listen(values.add);
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await repository.save(
      initial.copyWith(
        themePreference: ThemePreference.light,
        onboardingComplete: true,
      ),
    );
    await pumpEventQueue();

    expect(values, isNotEmpty);
    expect(values.last.themePreference, ThemePreference.light);
    expect(values.last.onboardingComplete, isTrue);
  });
}
