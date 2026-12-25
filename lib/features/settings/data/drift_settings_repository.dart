import 'package:drift/drift.dart';
import 'package:subs_list/core/database/app_database.dart' as db;
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/settings_repository.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';

class DriftSettingsRepository implements SettingsRepository {
  DriftSettingsRepository(this._database);

  final db.AppDatabase _database;

  @override
  Future<AppSettings> loadOrCreate({
    required String defaultBaseCurrencyCode,
  }) {
    return _database.transaction(() async {
      final existing = await _selectRow();
      if (existing != null) return existing.toDomain();

      await _database
          .into(_database.appSettings)
          .insert(
            db.AppSettingsCompanion.insert(
              baseCurrencyCode: defaultBaseCurrencyCode,
            ),
          );

      final created = await _selectRow();
      return created!.toDomain();
    });
  }

  @override
  Stream<AppSettings> watchSettings() {
    return _selectRowQuery().watchSingle().map((row) => row.toDomain());
  }

  @override
  Future<AppSettings> update(
    AppSettings Function(AppSettings current) update,
  ) {
    return _database.transaction(() async {
      final existing = await _selectRow();
      if (existing == null) {
        throw StateError('Settings have not been initialized.');
      }

      final updated = update(existing.toDomain());
      await _writeRow(updated);
      return updated;
    });
  }

  @override
  Future<void> save(AppSettings settings) => _writeRow(settings);

  Future<void> _writeRow(AppSettings settings) {
    return _database
        .into(_database.appSettings)
        .insertOnConflictUpdate(
          db.AppSettingsCompanion(
            id: const Value(1),
            baseCurrencyCode: Value(settings.baseCurrencyCode),
            defaultReminderDays: Value(settings.defaultReminderDays),
            themeMode: Value(settings.themePreference.name),
            onboardingComplete: Value(settings.onboardingComplete),
            showNotificationDetails: Value(settings.showNotificationDetails),
            notificationRationaleShown: Value(
              settings.notificationRationaleShown,
            ),
            notificationRequestAttempted: Value(
              settings.notificationRequestAttempted,
            ),
          ),
        );
  }

  Future<db.AppSettingsRow?> _selectRow() {
    return _selectRowQuery().getSingleOrNull();
  }

  SimpleSelectStatement<db.AppSettings, db.AppSettingsRow> _selectRowQuery() {
    return _database.select(_database.appSettings)
      ..where((table) => table.id.equals(1));
  }
}

extension on db.AppSettingsRow {
  AppSettings toDomain() {
    return AppSettings(
      baseCurrencyCode: baseCurrencyCode,
      defaultReminderDays: defaultReminderDays,
      themePreference: ThemePreference.fromName(themeMode),
      onboardingComplete: onboardingComplete,
      showNotificationDetails: showNotificationDetails,
      notificationRationaleShown: notificationRationaleShown,
      notificationRequestAttempted: notificationRequestAttempted,
    );
  }
}
