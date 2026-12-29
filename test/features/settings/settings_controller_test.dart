import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  late ProviderContainer container;
  late SettingsController controller;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        deviceLocaleCurrencyCodeProvider.overrideWithValue('USD'),
      ],
    );
    await container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    controller = container.read(settingsControllerProvider);
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test('completeOnboarding persists Base Currency and completion', () async {
    await controller.completeOnboarding(baseCurrencyCode: 'JPY');

    final saved = await container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');

    expect(saved.baseCurrencyCode, 'JPY');
    expect(saved.onboardingComplete, isTrue);
  });

  test('setBaseCurrency rejects unknown currency codes', () async {
    await expectLater(
      controller.setBaseCurrency('NOT_A_CODE'),
      throwsArgumentError,
    );

    final saved = await container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.baseCurrencyCode, 'USD');
  });

  test('setDefaultReminderDays enforces the 0 to 60 day range', () async {
    await controller.setDefaultReminderDays(SettingsDefaults.minReminderDays);
    await controller.setDefaultReminderDays(SettingsDefaults.maxReminderDays);

    final repository = container.read(settingsRepositoryProvider);
    var saved = await repository.loadOrCreate(
      defaultBaseCurrencyCode: 'USD',
    );
    expect(saved.defaultReminderDays, SettingsDefaults.maxReminderDays);

    await expectLater(
      controller.setDefaultReminderDays(-1),
      throwsArgumentError,
    );
    await expectLater(
      controller.setDefaultReminderDays(61),
      throwsArgumentError,
    );

    saved = await repository.loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.defaultReminderDays, SettingsDefaults.maxReminderDays);
  });

  test('persists theme, notification-detail visibility, and rationale flags', () async {
    await controller.setThemePreference(ThemePreference.dark);
    await controller.setShowNotificationDetails(false);
    await controller.setNotificationRationaleShown(true);
    await container
        .read(settingsRepositoryProvider)
        .update(
          (current) => current.copyWith(notificationRequestAttempted: true),
        );

    final saved = await container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');

    expect(saved.themePreference, ThemePreference.dark);
    expect(saved.showNotificationDetails, isFalse);
    expect(saved.notificationRationaleShown, isTrue);
    expect(saved.notificationRequestAttempted, isTrue);
  });
}
