import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/core/errors/app_errors.dart';
import 'package:subs_list/features/settings/data/drift_settings_repository.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/domain/settings_repository.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase(
    driftDatabase(
      name: 'subs_list',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
        onResult: (result) {
          if (result.chosenImplementation ==
              WasmStorageImplementation.inMemory) {
            throw const StorageUnavailableException();
          }
        },
      ),
    ),
  );
  ref.onDispose(() async {
    try {
      await database.close();
    } catch (_) {
      // A failed or already-closed database must not block disposal/retry.
    }
  });
  return database;
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
});

final deviceLocaleNameProvider = Provider<String>((ref) {
  return WidgetsBinding.instance.platformDispatcher.locale.toString();
});

final deviceLocaleCurrencyCodeProvider = Provider<String>((ref) {
  return CurrencyCatalog.codeForLocale(ref.watch(deviceLocaleNameProvider));
});

final baseCurrencyProvider = Provider<Currency>((ref) {
  final settings = ref.watch(appSettingsProvider).value;
  return CurrencyCatalog.byCode(
    settings?.baseCurrencyCode ?? CurrencyCatalog.fallbackCode,
  );
});

final appSettingsProvider = StreamProvider<AppSettings>((ref) async* {
  final repository = ref.watch(settingsRepositoryProvider);
  final defaultCurrencyCode = ref.watch(deviceLocaleCurrencyCodeProvider);

  await repository.loadOrCreate(
    defaultBaseCurrencyCode: defaultCurrencyCode,
  );
  yield* repository.watchSettings();
});

class SettingsController {
  const SettingsController(this._ref);

  final Ref _ref;

  SettingsRepository get _repository =>
      _ref.read(settingsRepositoryProvider);

  Future<void> completeOnboarding({required String baseCurrencyCode}) async {
    _validateCurrency(baseCurrencyCode);
    await _repository.update(
      (current) => current.copyWith(
        baseCurrencyCode: baseCurrencyCode,
        onboardingComplete: true,
      ),
    );
  }

  Future<void> setBaseCurrency(String currencyCode) async {
    _validateCurrency(currencyCode);
    await _repository.update(
      (current) => current.copyWith(baseCurrencyCode: currencyCode),
    );
  }

  Future<void> setDefaultReminderDays(int days) async {
    if (days < SettingsDefaults.minReminderDays ||
        days > SettingsDefaults.maxReminderDays) {
      throw ArgumentError.value(
        days,
        'days',
        'Must be between ${SettingsDefaults.minReminderDays} and '
            '${SettingsDefaults.maxReminderDays}.',
      );
    }

    await _repository.update(
      (current) => current.copyWith(defaultReminderDays: days),
    );
  }

  Future<void> setThemePreference(ThemePreference preference) async {
    await _repository.update(
      (current) => current.copyWith(themePreference: preference),
    );
  }

  Future<void> setShowNotificationDetails(bool value) async {
    await _repository.update(
      (current) => current.copyWith(showNotificationDetails: value),
    );
  }

  Future<void> setNotificationRationaleShown(bool value) async {
    await _repository.update(
      (current) => current.copyWith(notificationRationaleShown: value),
    );
  }

  void _validateCurrency(String currencyCode) {
    if (CurrencyCatalog.find(currencyCode) == null) {
      throw ArgumentError.value(
        currencyCode,
        'currencyCode',
        'Unknown ISO 4217 currency code.',
      );
    }
  }
}

final settingsControllerProvider = Provider<SettingsController>((ref) {
  return SettingsController(ref);
});
