import 'package:subs_list/features/settings/domain/app_settings.dart';

abstract interface class SettingsRepository {
  Future<AppSettings> loadOrCreate({required String defaultBaseCurrencyCode});

  Stream<AppSettings> watchSettings();

  Future<AppSettings> update(AppSettings Function(AppSettings current) update);

  Future<void> save(AppSettings settings);
}
