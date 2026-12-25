import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/features/settings/domain/settings_repository.dart';

enum ReminderPermissionResult {
  notSupported,
  alreadyGranted,
  alreadyDenied,
  alreadyAttempted,
  dismissed,
  granted,
  denied,
  failed,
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
  Future<ReminderPermissionResult>? _inFlightRequest;

  Future<ReminderPermissionResult> maybeAutoRequest({
    required Future<bool> Function() showRationale,
  }) {
    return _singleFlight(
      () => _maybeAutoRequest(showRationale: showRationale),
    );
  }

  Future<ReminderPermissionResult> manualRequestIfUndetermined({
    required Future<bool> Function() showRationale,
  }) {
    return _singleFlight(
      () => _manualRequestIfUndetermined(showRationale: showRationale),
    );
  }

  Future<ReminderPermissionResult> _singleFlight(
    Future<ReminderPermissionResult> Function() action,
  ) {
    final inFlight = _inFlightRequest;
    if (inFlight != null) return inFlight;

    final future = action();
    _inFlightRequest = future;
    future.then<void>(
      (_) {
        if (identical(_inFlightRequest, future)) {
          _inFlightRequest = null;
        }
      },
      onError: (_, _) {
        if (identical(_inFlightRequest, future)) {
          _inFlightRequest = null;
        }
      },
    );
    return future;
  }

  Future<ReminderPermissionResult> _maybeAutoRequest({
    required Future<bool> Function() showRationale,
  }) async {
    if (!gateway.platform.supportsScheduledReminders) {
      return ReminderPermissionResult.notSupported;
    }

    await settingsRepository.loadOrCreate(
      defaultBaseCurrencyCode: fallbackBaseCurrencyCode,
    );

    final NotificationPermissionStatus status;
    try {
      status = await gateway.permissionStatus();
    } catch (_) {
      return ReminderPermissionResult.failed;
    }
    if (status != NotificationPermissionStatus.undetermined) {
      await _markPermissionObserved();
      return status == NotificationPermissionStatus.granted
          ? ReminderPermissionResult.alreadyGranted
          : ReminderPermissionResult.alreadyDenied;
    }

    var claimed = false;
    await settingsRepository.update((current) {
      if (current.notificationRationaleShown) return current;
      claimed = true;
      return current.copyWith(notificationRationaleShown: true);
    });
    if (!claimed) return ReminderPermissionResult.alreadyAttempted;

    return _requestAfterRationale(showRationale);
  }

  Future<ReminderPermissionResult> _manualRequestIfUndetermined({
    required Future<bool> Function() showRationale,
  }) async {
    if (!gateway.platform.supportsScheduledReminders) {
      return ReminderPermissionResult.notSupported;
    }

    await settingsRepository.loadOrCreate(
      defaultBaseCurrencyCode: fallbackBaseCurrencyCode,
    );

    final NotificationPermissionStatus status;
    try {
      status = await gateway.permissionStatus();
    } catch (_) {
      return ReminderPermissionResult.failed;
    }
    if (status != NotificationPermissionStatus.undetermined) {
      await _markPermissionObserved();
      return status == NotificationPermissionStatus.granted
          ? ReminderPermissionResult.alreadyGranted
          : ReminderPermissionResult.alreadyDenied;
    }

    return _requestAfterRationale(showRationale);
  }

  Future<void> _markPermissionObserved() async {
    await settingsRepository.update(
      (current) => current.notificationRequestAttempted
          ? current
          : current.copyWith(notificationRequestAttempted: true),
    );
  }

  Future<ReminderPermissionResult> _requestAfterRationale(
    Future<bool> Function() showRationale,
  ) async {
    final shouldPrompt = await showRationale();
    if (!shouldPrompt) return ReminderPermissionResult.dismissed;

    await settingsRepository.update(
      (current) => current.notificationRationaleShown
          ? current
          : current.copyWith(notificationRationaleShown: true),
    );

    try {
      final status = await gateway.requestPermission();
      await settingsRepository.update(
        (current) => current.copyWith(notificationRequestAttempted: true),
      );
      return status == NotificationPermissionStatus.granted
          ? ReminderPermissionResult.granted
          : ReminderPermissionResult.denied;
    } catch (_) {
      return ReminderPermissionResult.failed;
    }
  }
}
