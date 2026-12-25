import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/notifications/local_notification_gateway.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('refreshes the local timezone before scheduling', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    var zone = 'America/New_York';
    final plugin = _FakePluginAdapter();
    final gateway = LocalNotificationGateway(
      adapter: plugin,
      localTimezoneIdentifier: () async => zone,
    );

    expect((await gateway.initialize()).isSuccess, isTrue);
    final scheduledAt = DateTime(2026, 12, 31, 9);

    expect(
      (await gateway.schedule([
        ScheduledNotification(
          id: 1,
          title: 'First',
          body: 'Body',
          scheduledAt: scheduledAt,
        ),
      ])).isSuccess,
      isTrue,
    );
    expect(plugin.scheduledDates.single.location.name, 'America/New_York');
    expect(plugin.scheduledDates.single.hour, 9);
    expect(
      plugin.scheduledModes.single,
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
    final settings = plugin.initializeSettings!.android!;
    expect(settings.defaultIcon, 'ic_stat_renewal');
    final darwin = plugin.initializeSettings!.iOS!;
    expect(darwin.requestAlertPermission, isFalse);
    expect(darwin.requestBadgePermission, isFalse);
    expect(darwin.requestSoundPermission, isFalse);

    zone = 'Asia/Tokyo';
    expect(
      (await gateway.schedule([
        ScheduledNotification(
          id: 2,
          title: 'Second',
          body: 'Body',
          scheduledAt: scheduledAt,
        ),
      ])).isSuccess,
      isTrue,
    );

    expect(plugin.scheduledDates.last.location.name, 'Asia/Tokyo');
    expect(plugin.scheduledDates.last.hour, 9);
    expect(plugin.initializeCalls, 1);
  });

  test('cancels a single notification by id', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final plugin = _FakePluginAdapter();
    final gateway = LocalNotificationGateway(
      adapter: plugin,
      localTimezoneIdentifier: () async => 'America/New_York',
    );

    final result = await gateway.cancel(4242);

    expect(result.isSuccess, isTrue);
    expect(plugin.cancelledIds, [4242]);
  });

  test('cancelAll clears only pending notifications', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final plugin = _FakePluginAdapter();
    final gateway = LocalNotificationGateway(
      adapter: plugin,
      localTimezoneIdentifier: () async => 'America/New_York',
    );

    final result = await gateway.cancelAll();

    expect(result.isSuccess, isTrue);
    expect(plugin.cancelAllPendingCalls, 1);
  });

  test('memoizes concurrent initialization calls', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final plugin = _FakePluginAdapter()..initializeGate = Completer<void>();
    var timezoneCalls = 0;
    final gateway = LocalNotificationGateway(
      adapter: plugin,
      localTimezoneIdentifier: () async {
        timezoneCalls++;
        return 'America/New_York';
      },
    );

    final first = gateway.initialize();
    final second = gateway.initialize();
    await Future<void>.delayed(Duration.zero);
    expect(plugin.initializeCalls, 1);
    expect(timezoneCalls, 0);

    plugin.initializeGate!.complete();
    final results = await Future.wait([first, second]);
    expect(results.every((result) => result.isSuccess), isTrue);
    expect(plugin.initializeCalls, 1);
  });

  test('propagates permission-request failures instead of reporting denial', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final gateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
    );

    await expectLater(gateway.requestPermission(), throwsStateError);
  });

  test('propagates permission-status failures to the sync layer', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final gateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      notificationsEnabled: () async => throw StateError('channel failed'),
    );

    await expectLater(gateway.permissionStatus(), throwsStateError);
  });

  test('single-flights permission requests and maps the result', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    var calls = 0;
    final gate = Completer<bool?>();
    final gateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      requestPermissionResult: () {
        calls++;
        return gate.future;
      },
    );

    final first = gateway.requestPermission();
    final second = gateway.requestPermission();
    await Future<void>.delayed(Duration.zero);
    expect(calls, 1);
    gate.complete(true);
    final results = await Future.wait([first, second]);
    expect(results, [
      NotificationPermissionStatus.granted,
      NotificationPermissionStatus.granted,
    ]);
    expect(calls, 1);

    final deniedGateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      requestPermissionResult: () async => false,
    );
    expect(
      await deniedGateway.requestPermission(),
      NotificationPermissionStatus.denied,
    );

    final incompleteGateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      requestPermissionResult: () async => null,
    );
    await expectLater(
      incompleteGateway.requestPermission(),
      throwsStateError,
    );
  });

  test('maps system-settings opening success and failure', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    var opened = true;
    final gateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      openSystemSettingsResult: () async => opened,
    );

    expect(await gateway.openSystemSettings(), isTrue);
    opened = false;
    expect(await gateway.openSystemSettings(), isFalse);

    final throwingGateway = LocalNotificationGateway(
      adapter: _FakePluginAdapter(),
      localTimezoneIdentifier: () async => 'America/New_York',
      openSystemSettingsResult: () async => throw StateError('failed'),
    );
    expect(await throwingGateway.openSystemSettings(), isFalse);
  });

  test(
    'distinguishes undetermined, denied, and granted permission states',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      var enabled = false;
      var requestAttempted = false;
      final gateway = LocalNotificationGateway(
        adapter: _FakePluginAdapter(),
        localTimezoneIdentifier: () async => 'America/New_York',
        notificationsEnabled: () async => enabled,
        wasPermissionRequested: () async => requestAttempted,
      );

      expect(
        await gateway.permissionStatus(),
        NotificationPermissionStatus.undetermined,
      );

      requestAttempted = true;
      expect(
        await gateway.permissionStatus(),
        NotificationPermissionStatus.denied,
      );

      enabled = true;
      expect(
        await gateway.permissionStatus(),
        NotificationPermissionStatus.granted,
      );

      enabled = false;
      expect(
        await gateway.permissionStatus(),
        NotificationPermissionStatus.denied,
      );
    },
  );
}

class _FakePluginAdapter implements NotificationPluginAdapter {
  int initializeCalls = 0;
  int cancelAllPendingCalls = 0;
  Completer<void>? initializeGate;
  InitializationSettings? initializeSettings;
  final List<tz.TZDateTime> scheduledDates = [];
  final List<AndroidScheduleMode> scheduledModes = [];
  final List<int> cancelledIds = [];

  @override
  Future<bool?> initialize({required InitializationSettings settings}) async {
    initializeCalls++;
    initializeSettings = settings;
    await initializeGate?.future;
    return true;
  }

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() {
    return null;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
  }) async {
    scheduledDates.add(scheduledDate);
    scheduledModes.add(androidScheduleMode);
  }

  @override
  Future<void> cancel({required int id}) async {
    cancelledIds.add(id);
  }

  @override
  Future<void> cancelAllPendingNotifications() async {
    cancelAllPendingCalls++;
  }

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    return const [];
  }
}
