import 'package:subs_list/features/settings/domain/theme_preference.dart';

abstract final class SettingsDefaults {
  static const defaultReminderDays = 3;
  static const minReminderDays = 0;
  static const maxReminderDays = 60;
  static const themePreference = ThemePreference.system;
  static const showNotificationDetails = true;
  static const notificationRationaleShown = false;
  static const notificationRequestAttempted = false;
}

class AppSettings {
  const AppSettings({
    required this.baseCurrencyCode,
    required this.defaultReminderDays,
    required this.themePreference,
    required this.onboardingComplete,
    required this.showNotificationDetails,
    required this.notificationRationaleShown,
    required this.notificationRequestAttempted,
  });

  factory AppSettings.defaults({
    required String baseCurrencyCode,
    bool onboardingComplete = false,
  }) {
    return AppSettings(
      baseCurrencyCode: baseCurrencyCode,
      defaultReminderDays: SettingsDefaults.defaultReminderDays,
      themePreference: SettingsDefaults.themePreference,
      onboardingComplete: onboardingComplete,
      showNotificationDetails: SettingsDefaults.showNotificationDetails,
      notificationRationaleShown: SettingsDefaults.notificationRationaleShown,
      notificationRequestAttempted:
          SettingsDefaults.notificationRequestAttempted,
    );
  }

  final String baseCurrencyCode;
  final int defaultReminderDays;
  final ThemePreference themePreference;
  final bool onboardingComplete;
  final bool showNotificationDetails;
  final bool notificationRationaleShown;
  final bool notificationRequestAttempted;

  AppSettings copyWith({
    String? baseCurrencyCode,
    int? defaultReminderDays,
    ThemePreference? themePreference,
    bool? onboardingComplete,
    bool? showNotificationDetails,
    bool? notificationRationaleShown,
    bool? notificationRequestAttempted,
  }) {
    return AppSettings(
      baseCurrencyCode: baseCurrencyCode ?? this.baseCurrencyCode,
      defaultReminderDays: defaultReminderDays ?? this.defaultReminderDays,
      themePreference: themePreference ?? this.themePreference,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      showNotificationDetails:
          showNotificationDetails ?? this.showNotificationDetails,
      notificationRationaleShown:
          notificationRationaleShown ?? this.notificationRationaleShown,
      notificationRequestAttempted:
          notificationRequestAttempted ?? this.notificationRequestAttempted,
    );
  }
}
