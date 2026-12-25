import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/database/app_database.dart' hide AppSettings;
import 'package:subs_list/features/settings/data/drift_settings_repository.dart';
import 'package:subs_list/features/subscriptions/data/drift_subscription_repository.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

void main() {
  final now = DateTime.utc(2026, 12, 24, 12);

  late AppDatabase database;
  late DriftSubscriptionRepository repository;
  var databaseClosed = false;

  setUp(() {
    databaseClosed = false;
    database = AppDatabase(NativeDatabase.memory());
    repository = DriftSubscriptionRepository(database, now: () => now);
  });

  tearDown(() async {
    if (!databaseClosed) {
      await database.close();
    }
  });

  test('creates a Subscription with defaults and persists all fields', () async {
    final created = await repository.create(
      SubscriptionDraft(
        name: '  Netflix  ',
        priceMinor: 1599,
        billingCycle: BillingCycle.monthly,
        nextRenewalDate: DateTime(2026, 12, 31),
        category: '  Streaming   Services  ',
        reminderEnabled: true,
        reminderDaysBefore: 7,
        notes: '  Family plan  ',
      ),
    );

    expect(
      created.id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ),
      ),
    );
    expect(created.name, 'Netflix');
    expect(created.priceMinor, 1599);
    expect(created.billingCycle.unit, BillingCycleUnit.month);
    expect(created.billingCycle.count, 1);
    expect(created.anchorDate, DateTime(2026, 12, 31));
    expect(created.nextRenewalDate, DateTime(2026, 12, 31));
    expect(created.category, 'Streaming Services');
    expect(created.reminderEnabled, isTrue);
    expect(created.reminderDaysBefore, 7);
    expect(created.status, SubscriptionStatus.active);
    expect(created.notes, 'Family plan');
    expect(created.notificationId, inInclusiveRange(1, 2000000));
    expect(created.createdAt, now);
    expect(created.updatedAt, now);

    final loaded = await repository.watchById(created.id).first;
    expect(loaded, isNotNull);
    expect(loaded!.name, 'Netflix');
    expect(loaded.priceMinor, 1599);
    expect(loaded.category, 'Streaming Services');
    expect(loaded.notes, 'Family plan');
    expect(loaded.notificationId, created.notificationId);
  });

  test('round-trips a custom Billing Cycle', () async {
    final created = await repository.create(
      _draft(
        name: 'Gym',
        billingCycle: const BillingCycle(
          count: 2,
          unit: BillingCycleUnit.week,
        ),
        nextRenewalDate: DateTime(2027, 1, 5),
      ),
    );

    final loaded = await repository.watchById(created.id).first;
    expect(loaded!.billingCycle.count, 2);
    expect(loaded.billingCycle.unit, BillingCycleUnit.week);
    expect(loaded.billingCycle.label, 'Every 2 weeks');
  });

  test('watches Subscriptions ordered by Next Renewal Date', () async {
    final later = await repository.create(
      _draft(name: 'Later', nextRenewalDate: DateTime(2027, 1, 10)),
    );
    final earliest = await repository.create(
      _draft(name: 'Earliest', nextRenewalDate: DateTime(2026, 12, 26)),
    );
    final middle = await repository.create(
      _draft(name: 'Middle', nextRenewalDate: DateTime(2027, 1, 1)),
    );

    final subscriptions = await repository.watchSubscriptions().first;

    expect(
      subscriptions.map((subscription) => subscription.id),
      [earliest.id, middle.id, later.id],
    );
  });

  test('generates unique base notification IDs', () async {
    final first = await repository.create(_draft(name: 'One'));
    final second = await repository.create(_draft(name: 'Two'));

    expect(first.notificationId, isNot(second.notificationId));
    expect(first.notificationId, inInclusiveRange(1, 2000000));
    expect(second.notificationId, inInclusiveRange(1, 2000000));
  });

  test('rejects invalid drafts before writing', () async {
    await expectLater(
      repository.create(_draft(name: '   ')),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(_draft(name: 'Negative price', priceMinor: -1)),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        _draft(
          name: 'Zero cycle',
          billingCycle: const BillingCycle(
            count: 0,
            unit: BillingCycleUnit.month,
          ),
        ),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(
        _draft(name: 'Past date', nextRenewalDate: DateTime(2026, 12, 23)),
      ),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(_draft(name: 'Bad reminder', reminderDaysBefore: 61)),
      throwsArgumentError,
    );
    await expectLater(
      repository.create(_draft(name: 'Long notes', notes: 'a' * 1001)),
      throwsArgumentError,
    );

    expect(await repository.watchSubscriptions().first, isEmpty);
  });

  test('persists Subscriptions across database reopen', () async {
    await database.close();
    databaseClosed = true;

    final directory = await Directory.systemTemp.createTemp(
      'subs_list_restart_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final databaseFile = File('${directory.path}/subs_list.sqlite');

    final firstConnection = AppDatabase(NativeDatabase(databaseFile));
    final created = await DriftSubscriptionRepository(
      firstConnection,
      now: () => now,
    ).create(_draft(name: 'Persisted'));
    await firstConnection.close();

    final reopened = AppDatabase(NativeDatabase(databaseFile));
    addTearDown(reopened.close);
    final loaded = await DriftSubscriptionRepository(
      reopened,
      now: () => now,
    ).watchSubscriptions().first;

    expect(loaded, hasLength(1));
    expect(loaded.single.id, created.id);
    expect(loaded.single.name, 'Persisted');
  });

  test('migration from v1 adds Subscriptions and preserves AppSettings', () async {
    await database.close();
    databaseClosed = true;

    final migrated = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDatabase) {
          rawDatabase.execute('''
            CREATE TABLE app_settings (
              id INTEGER NOT NULL DEFAULT 1,
              base_currency_code TEXT NOT NULL,
              default_reminder_days INTEGER NOT NULL DEFAULT 3,
              theme_mode TEXT NOT NULL DEFAULT 'system',
              onboarding_complete INTEGER NOT NULL DEFAULT 0,
              show_notification_details INTEGER NOT NULL DEFAULT 1,
              notification_rationale_shown INTEGER NOT NULL DEFAULT 0,
              PRIMARY KEY (id)
            )
          ''');
          rawDatabase.execute(
            "INSERT INTO app_settings (id, base_currency_code, "
            "default_reminder_days, theme_mode, onboarding_complete, "
            "show_notification_details, notification_rationale_shown) "
            "VALUES (1, 'GBP', 5, 'dark', 1, 1, 1)",
          );
          rawDatabase.execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(migrated.close);

    final settings = await DriftSettingsRepository(
      migrated,
    ).loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(settings.baseCurrencyCode, 'GBP');
    expect(settings.defaultReminderDays, 5);
    expect(settings.onboardingComplete, isTrue);
    expect(settings.notificationRationaleShown, isTrue);
    expect(settings.notificationRequestAttempted, isTrue);

    final migratedRepository = DriftSubscriptionRepository(
      migrated,
      now: () => now,
    );
    final created = await migratedRepository.create(_draft(name: 'Migrated'));
    expect(created.name, 'Migrated');
    expect(
      await migratedRepository.watchSubscriptions().first,
      hasLength(1),
    );

    final indexes = await migrated
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'index' "
          "AND tbl_name = 'subscriptions'",
        )
        .map((row) => row.read<String>('name'))
        .get();
    expect(
      indexes,
      containsAll([
        'idx_subscriptions_next_renewal_date',
        'idx_subscriptions_status',
      ]),
    );
  });
}

SubscriptionDraft _draft({
  required String name,
  int priceMinor = 999,
  BillingCycle billingCycle = BillingCycle.monthly,
  DateTime? nextRenewalDate,
  int reminderDaysBefore = 3,
  String? notes,
}) {
  return SubscriptionDraft(
    name: name,
    priceMinor: priceMinor,
    billingCycle: billingCycle,
    nextRenewalDate: nextRenewalDate ?? DateTime(2027, 1, 1),
    category: null,
    reminderEnabled: true,
    reminderDaysBefore: reminderDaysBefore,
    notes: notes,
  );
}
