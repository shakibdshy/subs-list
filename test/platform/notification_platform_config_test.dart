import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/notifications/local_notification_gateway.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';

void main() {
  testWidgets('Android scheduling uses inexact alarm mode', (tester) async {
    expect(
      LocalNotificationGateway.androidScheduleMode,
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  });

  testWidgets('reports unsupported scheduling on Windows and Linux', (
    tester,
  ) async {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(LocalNotificationGateway().platform, ReminderPlatform.unsupported);

    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    expect(LocalNotificationGateway().platform, ReminderPlatform.unsupported);

    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    expect(LocalNotificationGateway().platform, ReminderPlatform.macOS);
    expect(
      LocalNotificationGateway().platform.supportsScheduledReminders,
      isTrue,
    );
  });

  test('Android manifest configures reboot rescheduling without exact alarms', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();

    expect(
      manifest,
      contains(
        '<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>',
      ),
    );
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver',
      ),
    );
    expect(
      manifest,
      contains(
        'com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver',
      ),
    );
    expect(manifest, contains('android.intent.action.BOOT_COMPLETED'));
    expect(manifest, contains('android.intent.action.MY_PACKAGE_REPLACED'));
    expect(manifest, isNot(contains('SCHEDULE_EXACT_ALARM')));
    expect(manifest, isNot(contains('USE_EXACT_ALARM')));
  });

  test('iOS AppDelegate registers the notification center delegate', () {
    final appDelegate = File(
      'ios/Runner/AppDelegate.swift',
    ).readAsStringSync();

    expect(appDelegate, contains('import UserNotifications'));
    expect(
      appDelegate,
      contains('UNUserNotificationCenter.current().delegate'),
    );
  });
}
