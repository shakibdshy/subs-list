import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/fake_notification_gateway.dart';
import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets(
    'persists reminder controls from Settings defaults and resyncs edits',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway();
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ).copyWith(defaultReminderDays: 7),
        notificationGateway: gateway,
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);
      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();

      await _fillAddForm(tester, name: 'Netflix', price: '15.99');
      await _scrollToKey(
        tester,
        const Key('add-subscription-reminder-enabled'),
      );
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(const Key('add-subscription-reminder-enabled')),
            )
            .value,
        isTrue,
      );
      await _scrollToKey(tester, const Key('add-subscription-reminder-days'));
      expect(find.text('7 days before renewal'), findsOneWidget);

      final callsBeforeCreate = gateway.scheduleCalls;
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();

      expect(gateway.scheduleCalls, greaterThan(callsBeforeCreate));
      expect(gateway.scheduled, isNotEmpty);
      expect(gateway.scheduled.first.title, contains('Netflix'));

      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      expect(find.textContaining('7 days before renewal'), findsOneWidget);

      await tester.tap(find.byKey(const Key('edit-subscription-button')));
      await tester.pumpAndSettle();
      await _scrollToKey(tester, const Key('add-subscription-reminder-days'));
      await tester.tap(find.byKey(const Key('add-subscription-reminder-days')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('2').last);
      await tester.pumpAndSettle();

      final callsBeforeEdit = gateway.scheduleCalls;
      await tester.tap(find.byKey(const Key('edit-subscription-save')));
      await tester.pumpAndSettle();

      expect(gateway.scheduleCalls, greaterThan(callsBeforeEdit));
      expect(find.textContaining('2 days before renewal'), findsOneWidget);
      expect(gateway.scheduled.first.scheduledAt, DateTime(2027, 1, 22, 9));

      await tester.tap(find.byKey(const Key('edit-subscription-button')));
      await tester.pumpAndSettle();
      await _scrollToKey(
        tester,
        const Key('add-subscription-reminder-enabled'),
      );
      await tester.tap(
        find.byKey(const Key('add-subscription-reminder-enabled')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.text('Off'), findsOneWidget);
      expect(gateway.scheduled, isEmpty);
    },
  );

  testWidgets(
    'shows the rationale once and grants permission on saving a reminder Subscription',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(
        initialPermission: NotificationPermissionStatus.undetermined,
        permissionAfterRequest: NotificationPermissionStatus.granted,
      );
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);
      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      await _fillAddForm(tester, name: 'Netflix', price: '15.99');
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.text('Turn on renewal reminders?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
      await tester.pumpAndSettle();

      expect(gateway.requestPermissionCalls, 1);
      expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(gateway.scheduled, isNotEmpty);
      expect(gateway.scheduled.first.title, contains('Netflix'));
      final settings = await app.container
          .read(settingsRepositoryProvider)
          .loadOrCreate(defaultBaseCurrencyCode: 'USD');
      expect(settings.notificationRationaleShown, isTrue);

      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      await _fillAddForm(tester, name: 'Gym', price: '25');
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.text('Turn on renewal reminders?'), findsNothing);
      expect(gateway.requestPermissionCalls, 1);
      expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
      expect(find.text('Gym'), findsOneWidget);
    },
  );

  testWidgets('dismissing the rationale prevents future automatic prompts', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    await _fillAddForm(tester, name: 'Netflix', price: '15.99');
    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.text('Turn on renewal reminders?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminder-rationale-not-now')));
    await tester.pumpAndSettle();

    expect(gateway.requestPermissionCalls, 0);
    expect(gateway.scheduled, isEmpty);
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    final settings = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(settings.notificationRationaleShown, isTrue);

    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    await _fillAddForm(tester, name: 'Gym', price: '25');
    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.text('Turn on renewal reminders?'), findsNothing);
    expect(gateway.requestPermissionCalls, 0);
    expect(find.text('Gym'), findsOneWidget);
  });

  testWidgets(
    'denied permission saves the Subscription and exposes recovery in Settings',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(
        initialPermission: NotificationPermissionStatus.undetermined,
        permissionAfterRequest: NotificationPermissionStatus.denied,
      );
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);
      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      await _fillAddForm(tester, name: 'Netflix', price: '15.99');
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
      await tester.pumpAndSettle();

      expect(gateway.requestPermissionCalls, 1);
      expect(gateway.scheduled, isEmpty);
      expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.textContaining('Notifications are off'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      // Saving another reminder-enabled Subscription while denied shows the
      // non-blocking notice again without prompting.
      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      await _fillAddForm(tester, name: 'Gym', price: '25');
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();
      expect(find.text('Turn on renewal reminders?'), findsNothing);
      expect(gateway.requestPermissionCalls, 1);
      expect(find.textContaining('Notifications are off'), findsOneWidget);

      await _openSettings(tester);
      await _scrollToKey(tester, const Key('settings-notification-permission'));
      expect(find.textContaining('Denied'), findsOneWidget);
      expect(
        find.byKey(const Key('settings-open-system-settings')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('settings-open-system-settings')));
      await tester.pumpAndSettle();
      expect(gateway.openSystemSettingsCalls, 1);

      await _scrollToKey(tester, const Key('settings-retry-reminders'));
      await tester.tap(find.byKey(const Key('settings-retry-reminders')));
      await tester.pumpAndSettle();
      expect(find.text('Turn on renewal reminders?'), findsNothing);
      expect(gateway.requestPermissionCalls, 1);
    },
  );

  testWidgets('scheduling failures show retry on detail and Settings', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway()..failSchedule = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();

    await _scrollToKey(tester, const Key('detail-reminder-sync-error'));
    expect(
      find.text('Saved, but reminder could not be scheduled'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('detail-retry-reminders')), findsOneWidget);

    gateway.failSchedule = false;
    await tester.tap(find.byKey(const Key('detail-retry-reminders')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('detail-reminder-sync-error')), findsNothing);
    expect(gateway.scheduled, isNotEmpty);

    gateway.failSchedule = true;
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await _scrollToKey(tester, const Key('settings-show-notification-details'));
    await tester.tap(
      find.byKey(const Key('settings-show-notification-details')),
    );
    await tester.pumpAndSettle();
    await _scrollToKey(tester, const Key('settings-reminder-sync-error'));
    expect(
      find.descendant(
        of: find.byKey(const Key('settings-reminder-sync-error')),
        matching: find.text('Saved, but reminder could not be scheduled'),
      ),
      findsOneWidget,
    );

    gateway.failSchedule = false;
    await tester.tap(find.byKey(const Key('settings-reminder-sync-retry')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-reminder-sync-error')), findsNothing);
    expect(gateway.scheduled, isNotEmpty);
    expect(gateway.scheduled.first.title, 'Upcoming subscription renewal');
  });

  testWidgets('Settings shows unavailable when permission status fails', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway()..failPermissionStatus = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await pumpTestApp(tester, app);
    await _openSettings(tester);
    await _scrollToKey(tester, const Key('settings-notification-permission'));

    expect(find.text('Unavailable'), findsOneWidget);
  });

  testWidgets('Settings retry prompts only while permission is undetermined', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
      permissionAfterRequest: NotificationPermissionStatus.granted,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await pumpTestApp(tester, app);
    await _openSettings(tester);
    await _scrollToKey(tester, const Key('settings-notification-permission'));
    expect(find.text('Not requested yet'), findsOneWidget);

    await _scrollToKey(tester, const Key('settings-retry-reminders'));
    await tester.tap(find.byKey(const Key('settings-retry-reminders')));
    await tester.pumpAndSettle();
    expect(find.text('Turn on renewal reminders?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
    await tester.pumpAndSettle();

    expect(gateway.requestPermissionCalls, 1);
    final settings = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(settings.notificationRationaleShown, isTrue);

    await _scrollToKey(tester, const Key('settings-notification-permission'));
    expect(find.text('Allowed'), findsOneWidget);
  });

  testWidgets('pause, resume, cancel, and delete trigger reminder resyncs', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    final gym = await _seed(app, name: 'Gym');
    final netflix = await _seed(app, name: 'Netflix');

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    expect(gateway.scheduled.map((item) => item.id ~/ 1000).toSet(), {
      gym.notificationId,
      netflix.notificationId,
    });

    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, const Key('pause-subscription-button'));
    expect(
      gateway.scheduled.any((item) => item.id ~/ 1000 == gym.notificationId),
      isFalse,
    );
    expect(
      gateway.scheduled.any(
        (item) => item.id ~/ 1000 == netflix.notificationId,
      ),
      isTrue,
    );

    await _scrollAndTap(tester, const Key('resume-subscription-button'));
    expect(
      gateway.scheduled.any((item) => item.id ~/ 1000 == gym.notificationId),
      isTrue,
    );

    await _scrollAndTap(tester, const Key('cancel-subscription-button'));
    await tester.tap(find.byKey(const Key('confirm-cancel-subscription')));
    await tester.pumpAndSettle();
    expect(
      gateway.scheduled.any((item) => item.id ~/ 1000 == gym.notificationId),
      isFalse,
    );

    await _scrollAndTap(tester, const Key('delete-subscription-button'));
    await tester.tap(find.byKey(const Key('confirm-delete-subscription')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.text('Gym'), findsNothing);
    expect(
      gateway.scheduled.any((item) => item.id ~/ 1000 == gym.notificationId),
      isFalse,
    );
    expect(
      gateway.scheduled.any(
        (item) => item.id ~/ 1000 == netflix.notificationId,
      ),
      isTrue,
    );
  });

  testWidgets('app start replaces stale pending reminders', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway()..pendingIds = [111000, 222000];
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await pumpTestApp(tester, app);

    expect(gateway.cancelAllCalls, 1);
    expect(gateway.pendingIds, isNot(contains(111000)));
    expect(gateway.pendingIds, isNot(contains(222000)));
    expect(gateway.scheduled, isNotEmpty);
    expect(
      gateway.pendingIds,
      gateway.scheduled.map((item) => item.id).toList(),
    );
    expect(
      gateway.events.indexOf('cancelAll'),
      lessThan(gateway.events.indexOf('schedule')),
    );
  });

  testWidgets('resume normalizes schedules and resyncs reminders', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    var clock = DateTime(2026, 12, 24, 12);
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
      now: () => clock,
    );
    await _seed(app, name: 'Gym', nextRenewalDate: DateTime(2026, 12, 31));

    await pumpTestApp(tester, app);
    expect(gateway.scheduled.first.scheduledAt, DateTime(2026, 12, 28, 9));

    final callsBeforeResume = gateway.scheduleCalls;
    clock = DateTime(2027, 1, 15, 12);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(gateway.scheduleCalls, greaterThan(callsBeforeResume));
    expect(gateway.scheduled.first.scheduledAt, DateTime(2027, 1, 28, 9));
  });

  testWidgets('detects a local date change while the app stays open', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    var clock = DateTime(2026, 12, 24, 12);
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
      now: () => clock,
    );
    await _seed(
      app,
      name: 'Daily',
      nextRenewalDate: DateTime(2026, 12, 25),
      reminderDaysBefore: 0,
    );

    await pumpTestApp(tester, app);
    expect(gateway.scheduled.first.scheduledAt, DateTime(2026, 12, 25, 9));
    final callsBeforeChange = gateway.scheduleCalls;

    clock = DateTime(2026, 12, 25, 12);
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(gateway.scheduleCalls, greaterThan(callsBeforeChange));
    expect(gateway.scheduled.first.scheduledAt, DateTime(2027, 1, 25, 9));
  });

  testWidgets('Settings Base Currency change resyncs reminder content', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix', priceMinor: 1599);

    await pumpTestApp(tester, app);
    expect(gateway.scheduled.first.body, contains(r'$15.99'));

    await _openSettings(tester);
    await _scrollToKey(tester, const Key('settings-base-currency'));
    await tester.tap(find.byKey(const Key('settings-base-currency')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('currency-search-field')),
      'JPY',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('currency-option-JPY')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('base-currency-confirm')));
    await tester.pumpAndSettle();

    expect(gateway.scheduled.first.body, contains('¥'));
    expect(gateway.scheduled.first.body, isNot(contains(r'$15.99')));
  });

  testWidgets('Settings detail toggle resyncs notification content', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await pumpTestApp(tester, app);
    expect(gateway.scheduled.first.title, contains('Netflix'));

    await _openSettings(tester);
    await _scrollToKey(tester, const Key('settings-show-notification-details'));
    await tester.tap(
      find.byKey(const Key('settings-show-notification-details')),
    );
    await tester.pumpAndSettle();

    expect(gateway.scheduled.first.title, 'Upcoming subscription renewal');
    expect(
      gateway.scheduled.first.body,
      'You have a subscription renewing soon.',
    );
  });

  testWidgets('form save persists when reminder scheduling fails', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway()..failSchedule = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    await _fillAddForm(tester, name: 'Netflix', price: '15.99');
    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    await _scrollToKey(tester, const Key('detail-reminder-sync-error'));
    expect(
      find.text('Saved, but reminder could not be scheduled'),
      findsOneWidget,
    );
  });

  testWidgets('Edit cycle, date, and reactivation resync reminders', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );
    await _seed(app, name: 'Netflix');

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-subscription-button')));
    await tester.pumpAndSettle();

    await _scrollToKey(tester, const Key('add-subscription-cycle'));
    await tester.tap(find.byKey(const Key('add-subscription-cycle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();
    final callsBeforeCycle = gateway.scheduleCalls;
    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();

    expect(gateway.scheduleCalls, greaterThan(callsBeforeCycle));
    expect(gateway.scheduled[1].scheduledAt, DateTime(2027, 1, 4, 9));

    await _scrollAndTap(tester, const Key('cancel-subscription-button'));
    await tester.tap(find.byKey(const Key('confirm-cancel-subscription')));
    await tester.pumpAndSettle();
    expect(gateway.scheduled, isEmpty);

    await tester.tap(find.byKey(const Key('edit-subscription-button')));
    await tester.pumpAndSettle();
    await _scrollToKey(tester, const Key('edit-subscription-status'));
    await tester.tap(find.byKey(const Key('edit-subscription-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Active').last);
    await tester.pumpAndSettle();
    await _scrollToKey(tester, const Key('add-subscription-date'));
    await tester.tap(find.byKey(const Key('add-subscription-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final callsBeforeReactivation = gateway.scheduleCalls;
    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();

    expect(gateway.scheduleCalls, greaterThan(callsBeforeReactivation));
    expect(gateway.scheduled, isNotEmpty);
  });

  testWidgets('detects a local timezone change while the app stays open', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    var timezone = 'UTC|0';
    final gateway = FakeNotificationGateway();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
      timeZoneSignature: (_) => timezone,
    );
    await _seed(app, name: 'Gym');

    await pumpTestApp(tester, app);
    final callsBeforeChange = gateway.scheduleCalls;

    timezone = 'Asia/Dhaka|360';
    await tester.pump(const Duration(minutes: 1));
    await tester.pumpAndSettle();

    expect(gateway.scheduleCalls, greaterThan(callsBeforeChange));
    expect(gateway.cancelAllCalls, greaterThan(callsBeforeChange));
    expect(gateway.scheduled, isNotEmpty);
    expect(gateway.scheduled.first.scheduledAt, DateTime(2026, 12, 28, 9));
    for (final item in gateway.scheduled) {
      expect(item.scheduledAt.hour, 9);
    }
  });

  testWidgets(
    'shows the rationale when saving an existing reminder-enabled Subscription',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(
        initialPermission: NotificationPermissionStatus.undetermined,
        permissionAfterRequest: NotificationPermissionStatus.granted,
      );
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );
      await _seed(app, name: 'Netflix');

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-subscription-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.text('Turn on renewal reminders?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
      await tester.pumpAndSettle();
      expect(gateway.requestPermissionCalls, 1);
      expect(gateway.scheduled, isNotEmpty);
    },
  );

  testWidgets(
    'shows the rationale when enabling reminders on an existing Subscription',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(
        initialPermission: NotificationPermissionStatus.undetermined,
        permissionAfterRequest: NotificationPermissionStatus.granted,
      );
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );
      final netflix = await _seed(app, name: 'Netflix', reminderEnabled: false);

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-subscription-button')));
      await tester.pumpAndSettle();

      await _scrollToKey(
        tester,
        const Key('add-subscription-reminder-enabled'),
      );
      await tester.tap(
        find.byKey(const Key('add-subscription-reminder-enabled')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('edit-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.text('Turn on renewal reminders?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
      await tester.pumpAndSettle();

      expect(gateway.requestPermissionCalls, 1);
      expect(
        find.byKey(const Key('subscription-detail-screen')),
        findsOneWidget,
      );
      expect(
        gateway.scheduled.any(
          (item) => item.id ~/ 1000 == netflix.notificationId,
        ),
        isTrue,
      );
      expect(find.textContaining('Enabled'), findsOneWidget);
    },
  );

  testWidgets(
    'Subscriptions list shows Due Soon beyond the Home top-five limit',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      for (var index = 0; index < 5; index++) {
        await _seed(
          app,
          name: 'Earlier $index',
          nextRenewalDate: DateTime(2026, 12, 24 + index),
          reminderEnabled: false,
        );
      }
      final dueSoon = await _seed(
        app,
        name: 'Due Sixth',
        nextRenewalDate: DateTime(2026, 12, 30),
        reminderDaysBefore: 7,
      );

      await pumpTestApp(tester, app);
      expect(find.byKey(Key('home-upcoming-${dueSoon.id}')), findsNothing);
      expect(find.byKey(const Key('home-next-renewal-due-soon')), findsNothing);

      await _openSubscriptions(tester);
      await _scrollToKey(
        tester,
        Key('subscription-row-due-soon-${dueSoon.id}'),
      );
      expect(
        find.byKey(Key('subscription-row-due-soon-${dueSoon.id}')),
        findsOneWidget,
      );

      await tester.ensureVisible(find.text('Due Sixth'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Due Sixth'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('subscription-detail-due-soon')),
        findsOneWidget,
      );
    },
  );

  testWidgets('permission request failures show a non-blocking notice', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final gateway = FakeNotificationGateway(
      initialPermission: NotificationPermissionStatus.undetermined,
    )..failRequestPermission = true;
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      notificationGateway: gateway,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    await _fillAddForm(tester, name: 'Netflix', price: '15.99');
    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reminder-rationale-continue')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.text('Netflix'), findsOneWidget);
    expect(
      find.textContaining('Could not request notification permission'),
      findsOneWidget,
    );
  });

  testWidgets(
    'unsupported platforms use in-app reminders without permission prompts',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(
        platform: ReminderPlatform.unsupported,
        initialPermission: NotificationPermissionStatus.undetermined,
      );
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );
      final dueSoon = await _seed(
        app,
        name: 'Soon',
        nextRenewalDate: DateTime(2026, 12, 26),
        reminderDaysBefore: 3,
      );

      await pumpTestApp(tester, app);

      expect(gateway.permissionStatusCalls, 0);
      expect(gateway.requestPermissionCalls, 0);
      expect(gateway.scheduleCalls, 0);
      expect(find.byKey(Key('home-upcoming-${dueSoon.id}')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(Key('home-upcoming-${dueSoon.id}')),
          matching: find.text('Due Soon'),
        ),
        findsOneWidget,
      );

      await _openSettings(tester);
      await _scrollToKey(tester, const Key('settings-reminders-platform-note'));
      expect(
        find.text('Reminders appear in-app while the app is open.'),
        findsOneWidget,
      );

      // Saving a reminder-enabled Subscription on an unsupported platform
      // also surfaces the in-app reminder note without prompting.
      await _openSubscriptions(tester);
      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      await _fillAddForm(tester, name: 'In App', price: '5');
      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();
      expect(find.text('In App'), findsOneWidget);
      expect(
        find.textContaining('Reminders appear in-app while the app is open.'),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('settings-notification-permission')),
        findsNothing,
      );
      expect(find.byKey(const Key('settings-retry-reminders')), findsNothing);
    },
  );

  testWidgets(
    'keeps Due Soon visible when an eligible Subscription falls outside the iOS cap',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final gateway = FakeNotificationGateway(platform: ReminderPlatform.ios);
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        notificationGateway: gateway,
      );
      for (final name in ['Daily A', 'Daily B', 'Daily C']) {
        await _seed(
          app,
          name: name,
          nextRenewalDate: DateTime(2026, 12, 24),
          cycle: const BillingCycle(count: 1, unit: BillingCycleUnit.day),
          reminderDaysBefore: 0,
        );
      }
      final unscheduled = await _seed(
        app,
        name: 'Monthly Due',
        nextRenewalDate: DateTime(2026, 12, 25),
        reminderDaysBefore: 3,
      );

      await pumpTestApp(tester, app);

      expect(gateway.platform.maxScheduledReminders, 64);
      expect(gateway.scheduled.length, 64);
      expect(
        gateway.scheduled.any(
          (item) => item.id ~/ 1000 == unscheduled.notificationId,
        ),
        isFalse,
      );
      expect(
        find.byKey(Key('home-upcoming-${unscheduled.id}')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(Key('home-upcoming-${unscheduled.id}')),
          matching: find.text('Due Soon'),
        ),
        findsOneWidget,
      );
    },
  );
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  int priceMinor = 1599,
  BillingCycle cycle = BillingCycle.monthly,
  DateTime? nextRenewalDate,
  bool reminderEnabled = true,
  int reminderDaysBefore = 3,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: priceMinor,
          billingCycle: cycle,
          nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 31),
          category: null,
          reminderEnabled: reminderEnabled,
          reminderDaysBefore: reminderDaysBefore,
          notes: null,
        ),
      );
}

Future<void> _fillAddForm(
  WidgetTester tester, {
  required String name,
  required String price,
}) async {
  await tester.enterText(find.byKey(const Key('add-subscription-name')), name);
  await tester.enterText(
    find.byKey(const Key('add-subscription-price')),
    price,
  );
  await _scrollToKey(tester, const Key('add-subscription-date'));
  await tester.tap(find.byKey(const Key('add-subscription-date')));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> _scrollToKey(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(
    find.byKey(key),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _openSubscriptions(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Subscriptions'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollAndTap(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}
