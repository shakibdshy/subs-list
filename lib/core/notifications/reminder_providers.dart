import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/date_formatting.dart';
import 'package:subs_list/core/notifications/local_notification_gateway.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_permission_flow.dart';
import 'package:subs_list/core/notifications/reminder_scheduler.dart';
import 'package:subs_list/core/notifications/reminder_sync_status.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

final notificationGatewayProvider = Provider<NotificationGateway>((ref) {
  final settingsRepository = ref.watch(settingsRepositoryProvider);
  final fallbackCurrencyCode = ref.watch(deviceLocaleCurrencyCodeProvider);

  return LocalNotificationGateway(
    wasPermissionRequested: () async {
      final settings = await settingsRepository.loadOrCreate(
        defaultBaseCurrencyCode: fallbackCurrencyCode,
      );
      return settings.notificationRequestAttempted;
    },
  );
});

final reminderPermissionFlowProvider = Provider<ReminderPermissionFlow>((ref) {
  return ReminderPermissionFlow(
    gateway: ref.watch(notificationGatewayProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
    fallbackBaseCurrencyCode: ref.watch(deviceLocaleCurrencyCodeProvider),
  );
});

final notificationPermissionStatusProvider =
    FutureProvider<NotificationPermissionStatus>((ref) async {
      final gateway = ref.watch(notificationGatewayProvider);
      if (!gateway.platform.supportsScheduledReminders) {
        return NotificationPermissionStatus.undetermined;
      }
      try {
        return await gateway.permissionStatus();
      } catch (_) {
        return NotificationPermissionStatus.undetermined;
      }
    });

class ReminderSyncStatusNotifier extends Notifier<ReminderSyncStatus> {
  @override
  ReminderSyncStatus build() => const ReminderSyncStatus.idle();

  void markSuccess() {
    state = const ReminderSyncStatus.success();
  }

  void markFailure({String? subscriptionId}) {
    state = ReminderSyncStatus.failure(subscriptionId: subscriptionId);
  }
}

final reminderSyncStatusProvider =
    NotifierProvider<ReminderSyncStatusNotifier, ReminderSyncStatus>(
      ReminderSyncStatusNotifier.new,
    );

class ReminderSyncController {
  ReminderSyncController(this._ref);

  final Ref _ref;
  Future<void> _tail = Future<void>.value();

  NotificationGateway get _gateway => _ref.read(notificationGatewayProvider);

  ReminderPermissionFlow get _permissionFlow =>
      _ref.read(reminderPermissionFlowProvider);

  Future<void> sync({String? subscriptionId}) {
    final run = _tail.then(
      (_) => _syncOnce(subscriptionId: subscriptionId),
    );
    _tail = run.then<void>((_) {}, onError: (_, _) {});
    return run;
  }

  Future<void> _syncOnce({String? subscriptionId}) async {
    final gateway = _gateway;
    final status = _ref.read(reminderSyncStatusProvider.notifier);

    if (!gateway.platform.supportsScheduledReminders) {
      status.markSuccess();
      return;
    }

    try {
      final initialized = await gateway.initialize();
      if (!initialized.isSuccess) {
        status.markFailure(subscriptionId: subscriptionId);
        return;
      }

      final permission = await gateway.permissionStatus();
      if (permission != NotificationPermissionStatus.granted) {
        final cancelled = await gateway.cancelAll();
        if (cancelled.isSuccess) {
          status.markSuccess();
        } else {
          status.markFailure(subscriptionId: subscriptionId);
        }
        return;
      }

      final cancelled = await gateway.cancelAll();
      if (!cancelled.isSuccess) {
        status.markFailure(subscriptionId: subscriptionId);
        return;
      }

      await ensureDateFormattingInitialized();
      final subscriptions = await _ref
          .read(subscriptionRepositoryProvider)
          .listAll();
      final settings = await _ref
          .read(settingsRepositoryProvider)
          .loadOrCreate(
            defaultBaseCurrencyCode: _ref.read(deviceLocaleCurrencyCodeProvider),
          );
      final notifications = ReminderScheduler.buildSchedule(
        subscriptions: subscriptions,
        now: _ref.read(nowProvider)(),
        platform: gateway.platform,
        showDetails: settings.showNotificationDetails,
        currency: CurrencyCatalog.byCode(settings.baseCurrencyCode),
        localeName: _ref.read(deviceLocaleNameProvider),
      );

      final scheduled = await gateway.schedule(notifications);
      if (!scheduled.isSuccess) {
        status.markFailure(subscriptionId: subscriptionId);
        return;
      }
      status.markSuccess();
    } catch (_) {
      status.markFailure(subscriptionId: subscriptionId);
    }
  }

  Future<ReminderPermissionResult> handleAutomaticReminderSave({
    required Future<bool> Function() showRationale,
    String? subscriptionId,
  }) async {
    ReminderPermissionResult result;
    try {
      result = await _permissionFlow.maybeAutoRequest(
        showRationale: showRationale,
      );
    } catch (_) {
      result = ReminderPermissionResult.failed;
    }
    await sync(subscriptionId: subscriptionId);
    _ref.invalidate(notificationPermissionStatusProvider);
    return result;
  }

  Future<ReminderPermissionResult> manualRetry({
    required Future<bool> Function() showRationale,
    String? subscriptionId,
  }) async {
    ReminderPermissionResult result;
    try {
      result = await _permissionFlow.manualRequestIfUndetermined(
        showRationale: showRationale,
      );
    } catch (_) {
      result = ReminderPermissionResult.failed;
    }
    await sync(subscriptionId: subscriptionId);
    _ref.invalidate(notificationPermissionStatusProvider);
    return result;
  }
}

final reminderSyncControllerProvider = Provider<ReminderSyncController>((ref) {
  return ReminderSyncController(ref);
});
