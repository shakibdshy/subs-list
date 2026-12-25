import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/features/settings/domain/settings_repository.dart';

enum ReminderPermissionResult {
  notSupported,
  alreadyDetermined,
  alreadyAttempted,
  dismissed,
  granted,
  denied,
}

class ReminderPermissionFlow {
  ReminderPermissionFlow({
    required this.gateway,
    required this.settingsRepository,
    required this.fallbackBaseCurrencyCode,
  });

  final NotificationGateway gateway;
  final SettingsRepository settingsRepository;
  final String fallbackBaseCurrencyCode;

  Future<ReminderPermissionResult> maybeAutoRequest({
    required Future<bool> Function() showRationale,
  }) async {
    if (!gateway.platform.supportsScheduledReminders) {
      return ReminderPermissionResult.notSupported;
    }

    final status = await _safePermissionStatus();
    if (status != NotificationPermissionStatus.undetermined) {
      return ReminderPermissionResult.alreadyDetermined;
    }

    final settings = await settingsRepository.loadOrCreate(
      defaultBaseCurrencyCode: fallbackBaseCurrencyCode,
    );
    if (settings.notificationRationaleShown) {
      return ReminderPermissionResult.alreadyAttempted;
    }

    await settingsRepository.update(
      (current) => current.copyWith(notificationRationaleShown: true),
    );
    return _requestAfterRationale(showRationale);
  }

  Future<ReminderPermissionResult> manualRequestIfUndetermined({
    required Future<bool> Function() showRationale,
  }) async {
    if (!gateway.platform.supportsScheduledReminders) {
      return ReminderPermissionResult.notSupported;
    }

    final status = await _safePermissionStatus();
    if (status != NotificationPermissionStatus.undetermined) {
      return ReminderPermissionResult.alreadyDetermined;
    }

    final settings = await settingsRepository.loadOrCreate(
      defaultBaseCurrencyCode: fallbackBaseCurrencyCode,
    );
    if (!settings.notificationRationaleShown) {
      await settingsRepository.update(
        (current) => current.copyWith(notificationRationaleShown: true),
      );
    }
    return _requestAfterRationale(showRationale);
  }

  Future<ReminderPermissionResult> _requestAfterRationale(
    Future<bool> Function() showRationale,
  ) async {
    final shouldPrompt = await showRationale();
    if (!shouldPrompt) return ReminderPermissionResult.dismissed;

    try {
      final status = await gateway.requestPermission();
      return status == NotificationPermissionStatus.granted
          ? ReminderPermissionResult.granted
          : ReminderPermissionResult.denied;
    } catch (_) {
      return ReminderPermissionResult.denied;
    }
  }

  Future<NotificationPermissionStatus> _safePermissionStatus() async {
    try {
      return await gateway.permissionStatus();
    } catch (_) {
      return NotificationPermissionStatus.denied;
    }
  }
}
