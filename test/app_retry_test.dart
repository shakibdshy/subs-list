import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/core/notifications/reminder_providers.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

import 'support/fake_notification_gateway.dart';

void main() {
  testWidgets('Retry rebuilds the database after a startup open failure', (
    tester,
  ) async {
    var attempts = 0;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          attempts++;
          if (attempts == 1) {
            throw StateError('database open failed');
          }
          final database = AppDatabase(NativeDatabase.memory());
          ref.onDispose(database.close);
          return database;
        }),
        deviceLocaleNameProvider.overrideWithValue('en_US'),
        deviceLocaleCurrencyCodeProvider.overrideWithValue('USD'),
        notificationGatewayProvider.overrideWithValue(
          FakeNotificationGateway(),
        ),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SubsListApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app-error-screen')), findsOneWidget);
    expect(attempts, 1);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.byKey(const Key('onboarding-screen')), findsOneWidget);
  });

  testWidgets('subscription retries keep the database and settings intact', (
    tester,
  ) async {
    var databaseCreates = 0;
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWith((ref) {
          databaseCreates++;
          final database = AppDatabase(NativeDatabase.memory());
          ref.onDispose(database.close);
          return database;
        }),
        deviceLocaleNameProvider.overrideWithValue('en_US'),
        deviceLocaleCurrencyCodeProvider.overrideWithValue('USD'),
        notificationGatewayProvider.overrideWithValue(
          FakeNotificationGateway(),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, child) => TextButton(
              onPressed: () => retrySubscriptionData(ref),
              child: const Text('retry subscriptions'),
            ),
          ),
        ),
      ),
    );
    expect(databaseCreates, 1);

    await tester.tap(find.text('retry subscriptions'));
    await tester.pumpAndSettle();

    expect(databaseCreates, 1);
    expect(
      await container
          .read(settingsRepositoryProvider)
          .loadOrCreate(defaultBaseCurrencyCode: 'USD'),
      isNotNull,
    );
  });
}
