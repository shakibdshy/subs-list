import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/notifications/reminder_sync_status.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/fake_notification_gateway.dart';
import '../../support/test_app.dart';

void main() {
  test('sync cancels stale reminders and schedules only eligible Subscriptions', () async {
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    final active = await _seed(app, name: 'Active');
    final paused = await _seed(app, name: 'Paused');
    final canceled = await _seed(app, name: 'Canceled');
    final reminderOff = await _seed(app, name: 'Reminder Off', reminderEnabled: false);
    final repository = app.container.read(subscriptionRepositoryProvider);
    await repository.pause(paused.id);
    await repository.cancel(canceled.id);

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(gateway.cancelAllCalls, 1);
    expect(gateway.scheduleCalls, 1);
    expect(gateway.scheduled, isNotEmpty);
    expect(
      gateway.scheduled.every(
        (item) => item.id ~/ 1000 == active.notificationId,
      ),
      isTrue,
    );
    expect(
      gateway.scheduled.any(
        (item) => item.id ~/ 1000 == reminderOff.notificationId,
      ),
      isFalse,
    );
    expect(gateway.pendingIds, gateway.scheduled.map((item) => item.id).toList());
    expect(
      gateway.scheduled.every((item) => item.scheduledAt.hour == 9),
      isTrue,
    );
    expect(
      app.container.read(reminderSyncStatusProvider).hasError,
      isFalse,
    );
  });

  test('re-sync replaces stale occurrences without duplicates', () async {
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    final subscription = await _seed(app, name: 'Netflix');
    final controller = app.container.read(reminderSyncControllerProvider);

    await controller.sync();
    final firstIds = List.of(gateway.scheduled.map((item) => item.id));
    expect(firstIds.toSet().length, firstIds.length);
    expect(gateway.scheduled.first.scheduledAt, DateTime(2026, 12, 28, 9));

    await app.container
        .read(subscriptionRepositoryProvider)
        .update(
          subscription.id,
          SubscriptionDraft(
            name: subscription.name,
            priceMinor: subscription.priceMinor,
            billingCycle: subscription.billingCycle,
            nextRenewalDate: DateTime(2027, 1, 15),
            category: subscription.category,
            reminderEnabled: subscription.reminderEnabled,
            reminderDaysBefore: subscription.reminderDaysBefore,
            notes: subscription.notes,
          ),
        );
    await controller.sync();

    expect(gateway.cancelAllCalls, 2);
    expect(gateway.scheduleCalls, 2);
    final secondIds = gateway.scheduled.map((item) => item.id).toList();
    expect(secondIds.toSet().length, secondIds.length);
    expect(gateway.scheduled.first.id, firstIds.first);
    expect(gateway.scheduled.first.scheduledAt, DateTime(2027, 1, 12, 9));
    expect(gateway.scheduled.first.body, contains('Jan 15, 2027'));
  });

  test('scheduling failures set in-memory status and clear after a later success', () async {
    final gateway = FakeNotificationGateway()..failSchedule = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');
    final controller = app.container.read(reminderSyncControllerProvider);

    await controller.sync();
    final failed = app.container.read(reminderSyncStatusProvider);
    expect(failed.hasError, isTrue);
    expect(failed.message, ReminderSyncStatus.defaultFailureMessage);

    gateway.failSchedule = false;
    await controller.sync();
    final recovered = app.container.read(reminderSyncStatusProvider);
    expect(recovered.hasError, isFalse);
    expect(gateway.scheduled, isNotEmpty);
  });

  test('scopes sync failures to the subscription that triggered them', () async {
    final gateway = FakeNotificationGateway()..failSchedule = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await app
        .container
        .read(reminderSyncControllerProvider)
        .sync(subscriptionId: 'sub-a');

    final failed = app.container.read(reminderSyncStatusProvider);
    expect(failed.subscriptionId, 'sub-a');
    expect(failed.affectsSubscription('sub-a'), isTrue);
    expect(failed.affectsSubscription('sub-b'), isFalse);
  });

  test('initialization failures surface the non-blocking sync error', () async {
    final gateway = FakeNotificationGateway()..failInitialize = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(app.container.read(reminderSyncStatusProvider).hasError, isTrue);
    expect(gateway.permissionStatusCalls, 0);
    expect(gateway.cancelAllCalls, 0);
    expect(gateway.scheduleCalls, 0);
  });

  test('permission-status failures mark sync failed without cancelling pending reminders', () async {
    final gateway = FakeNotificationGateway()..failPermissionStatus = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(app.container.read(reminderSyncStatusProvider).hasError, isTrue);
    expect(gateway.cancelAllCalls, 0);
    expect(gateway.scheduleCalls, 0);
  });

  test('cancel failures also surface the non-blocking sync error', () async {
    final gateway = FakeNotificationGateway()..failCancel = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(app.container.read(reminderSyncStatusProvider).hasError, isTrue);
    expect(gateway.scheduleCalls, 0);
  });

  test('skips scheduling while permission is not granted and cancels pending reminders', () async {
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.denied,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(gateway.cancelAllCalls, 1);
    expect(gateway.scheduleCalls, 0);
    expect(gateway.pendingIds, isEmpty);
    expect(app.container.read(reminderSyncStatusProvider).hasError, isFalse);
  });

  test('unsupported platforms do not schedule or ask for permission', () async {
    final gateway = FakeNotificationGateway(
      platform: ReminderPlatform.unsupported,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(gateway.initializeCalls, 0);
    expect(gateway.permissionStatusCalls, 0);
    expect(gateway.cancelAllCalls, 0);
    expect(gateway.scheduleCalls, 0);
    expect(app.container.read(reminderSyncStatusProvider).hasError, isFalse);
  });

  test('notification-detail toggle resyncs content', () async {
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');
    final controller = app.container.read(reminderSyncControllerProvider);
    final settingsController = app.container.read(settingsControllerProvider);

    await controller.sync();
    expect(gateway.scheduled.first.title, contains('Netflix'));

    await settingsController.setShowNotificationDetails(false);
    await controller.sync();
    expect(gateway.scheduled.first.title, 'Upcoming subscription renewal');
    expect(
      gateway.scheduled.first.body,
      'You have a subscription renewing soon.',
    );

    await settingsController.setShowNotificationDetails(true);
    await controller.sync();
    expect(gateway.scheduled.first.title, contains('Netflix'));
  });

  test('syncs detailed reminders for non-English device locales', () async {
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
      localeName: 'de_DE',
    );
    await _seed(app, name: 'Netflix', priceMinor: 1599);

    await app.container.read(reminderSyncControllerProvider).sync();

    expect(app.container.read(reminderSyncStatusProvider).hasError, isFalse);
    expect(gateway.scheduled, isNotEmpty);
    expect(gateway.scheduled.first.body, contains('15,99'));
    expect(gateway.scheduled.first.body, isNot(contains('could not')));
  });

  test('base currency changes resync formatted notification content', () async {
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
      localeName: 'en_US',
    );
    await _seed(app, name: 'Netflix', priceMinor: 1599);
    final controller = app.container.read(reminderSyncControllerProvider);

    await controller.sync();
    expect(gateway.scheduled.first.body, contains(r'$15.99'));

    await app
        .container
        .read(settingsControllerProvider)
        .setBaseCurrency('JPY');
    await controller.sync();

    expect(gateway.scheduled.first.body, contains('¥'));
    expect(gateway.scheduled.first.body, isNot(contains(r'$15.99')));
  });
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  int priceMinor = 1599,
  DateTime? nextRenewalDate,
  bool reminderEnabled = true,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: priceMinor,
          billingCycle: BillingCycle.monthly,
          nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 31),
          category: null,
          reminderEnabled: reminderEnabled,
          reminderDaysBefore: 3,
          notes: null,
        ),
      );
}
