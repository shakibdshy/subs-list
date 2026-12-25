import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/features/settings/data/drift_settings_repository.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

import 'fake_notification_gateway.dart';

class TestApp {
  TestApp({
    required this.container,
    required this.database,
    required this.notificationGateway,
  });

  final ProviderContainer container;
  final AppDatabase database;
  final NotificationGateway notificationGateway;
}

Future<TestApp> createTestApp({
  AppSettings? settings,
  String defaultCurrencyCode = 'USD',
  String localeName = 'en_US',
  DateTime? today,
  DateTime Function()? now,
  NotificationGateway? notificationGateway,
  LocalTimeZoneSignature? timeZoneSignature,
}) async {
  final database = AppDatabase(NativeDatabase.memory());
  final repository = DriftSettingsRepository(database);
  await repository.loadOrCreate(defaultBaseCurrencyCode: defaultCurrencyCode);
  if (settings != null) {
    await repository.save(settings);
  }

  final gateway = notificationGateway ?? FakeNotificationGateway();
  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(database),
      deviceLocaleNameProvider.overrideWithValue(localeName),
      deviceLocaleCurrencyCodeProvider.overrideWithValue(defaultCurrencyCode),
      notificationGatewayProvider.overrideWithValue(gateway),
      nowProvider.overrideWithValue(
        now ?? () => today ?? DateTime(2026, 12, 24, 12),
      ),
      if (timeZoneSignature != null)
        localTimeZoneSignatureProvider.overrideWithValue(timeZoneSignature),
    ],
  );

  addTearDown(() async {
    container.dispose();
    await database.close();
  });

  return TestApp(
    container: container,
    database: database,
    notificationGateway: gateway,
  );
}

Future<void> pumpTestApp(WidgetTester tester, TestApp app) async {
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: app.container,
      child: const SubsListApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void setTestViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
