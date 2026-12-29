import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:subs_list/core/notifications/notification_gateway.dart';
import 'package:subs_list/core/notifications/reminder_scheduler.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

void main() {
  final usd = CurrencyCatalog.byCode('USD');

  setUpAll(() async {
    await initializeDateFormatting();
  });

  test('generates occurrences across the horizon with 09:00 fire times', () {
    final now = DateTime(2026, 12, 24, 12);
    final subscription = _subscription(
      notificationId: 42,
      name: 'Netflix',
      priceMinor: 1599,
      nextRenewalDate: DateTime(2026, 12, 31),
      reminderDaysBefore: 3,
    );

    final occurrences = ReminderScheduler.upcomingOccurrences(
      subscriptions: [subscription],
      now: now,
    );

    expect(occurrences, isNotEmpty);
    expect(occurrences.first.slot, 0);
    expect(occurrences.first.renewalDate, DateTime(2026, 12, 31));
    expect(occurrences.first.fireTime, DateTime(2026, 12, 28, 9));
    expect(occurrences[1].slot, 1);
    expect(occurrences[1].renewalDate, DateTime(2027, 1, 31));
    expect(occurrences[1].fireTime, DateTime(2027, 1, 28, 9));
    expect(occurrences[2].renewalDate, DateTime(2027, 2, 28));
    expect(occurrences[2].fireTime, DateTime(2027, 2, 25, 9));
    expect(occurrences[3].renewalDate, DateTime(2027, 3, 31));
    expect(occurrences[3].fireTime, DateTime(2027, 3, 28, 9));

    final horizonEnd = DateTime(2027, 12, 24, 12);
    for (final occurrence in occurrences) {
      expect(occurrence.fireTime.hour, 9);
      expect(occurrence.fireTime.isBefore(now), isFalse);
      expect(occurrence.fireTime.isAfter(horizonEnd), isFalse);
    }
  });

  test('skips a past fire time for the current cycle but schedules later ones', () {
    final now = DateTime(2026, 12, 31, 12);
    final subscription = _subscription(
      notificationId: 10,
      name: 'Gym',
      priceMinor: 2500,
      nextRenewalDate: DateTime(2026, 12, 31),
      reminderDaysBefore: 3,
    );

    final occurrences = ReminderScheduler.upcomingOccurrences(
      subscriptions: [subscription],
      now: now,
    );

    expect(occurrences, isNotEmpty);
    expect(occurrences.first.slot, 0);
    expect(occurrences.first.renewalDate, DateTime(2027, 1, 31));
    expect(occurrences.first.fireTime, DateTime(2027, 1, 28, 9));
  });

  test('sorts occurrences globally by fire time', () {
    final now = DateTime(2026, 12, 20, 12);
    final later = _subscription(
      notificationId: 1,
      name: 'Later',
      nextRenewalDate: DateTime(2026, 12, 30),
      reminderDaysBefore: 2,
    );
    final middle = _subscription(
      notificationId: 2,
      name: 'Middle',
      nextRenewalDate: DateTime(2026, 12, 29),
      reminderDaysBefore: 2,
    );
    final soonest = _subscription(
      notificationId: 3,
      name: 'Soonest',
      nextRenewalDate: DateTime(2026, 12, 28),
      reminderDaysBefore: 2,
    );

    final occurrences = ReminderScheduler.upcomingOccurrences(
      subscriptions: [later, soonest, middle],
      now: now,
    );

    expect(
      occurrences.take(3).map((occurrence) => occurrence.subscription.name),
      ['Soonest', 'Middle', 'Later'],
    );
  });

  test('derives per-occurrence IDs as notificationId * 1000 + slot', () {
    final subscription = _subscription(
      notificationId: 7,
      name: 'ID Check',
      nextRenewalDate: DateTime(2026, 12, 31),
    );
    final scheduled = ReminderScheduler.buildSchedule(
      subscriptions: [subscription],
      now: DateTime(2026, 12, 24, 12),
      platform: ReminderPlatform.android,
      showDetails: true,
      currency: usd,
      localeName: 'en_US',
    );

    expect(scheduled.take(3).map((item) => item.id), [7000, 7001, 7002]);
  });

  test('applies global platform caps and keeps IDs unique', () {
    final now = DateTime(2026, 12, 24, 8);
    final subscriptions = [
      _subscription(
        notificationId: 1,
        name: 'Daily One',
        nextRenewalDate: DateTime(2026, 12, 24),
        cycle: const BillingCycle(count: 1, unit: BillingCycleUnit.day),
        reminderDaysBefore: 0,
      ),
      _subscription(
        notificationId: 2,
        name: 'Daily Two',
        nextRenewalDate: DateTime(2026, 12, 24),
        cycle: const BillingCycle(count: 1, unit: BillingCycleUnit.day),
        reminderDaysBefore: 0,
      ),
    ];

    for (final (platform, expectedCap) in [
      (ReminderPlatform.ios, 64),
      (ReminderPlatform.android, 300),
      (ReminderPlatform.macOS, 300),
    ]) {
      final scheduled = ReminderScheduler.buildSchedule(
        subscriptions: subscriptions,
        now: now,
        platform: platform,
        showDetails: true,
        currency: usd,
        localeName: 'en_US',
      );

      expect(scheduled.length, expectedCap);
      expect(scheduled.map((item) => item.id).toSet().length, expectedCap);
      for (var index = 1; index < scheduled.length; index++) {
        expect(
          scheduled[index - 1].scheduledAt.isAfter(scheduled[index].scheduledAt),
          isFalse,
        );
      }
    }
  });

  test('includes only active, reminder-enabled Subscriptions with a date', () {
    final subscriptions = [
      _subscription(
        notificationId: 1,
        name: 'Active',
        nextRenewalDate: DateTime(2026, 12, 31),
      ),
      _subscription(
        notificationId: 2,
        name: 'Paused',
        nextRenewalDate: DateTime(2026, 12, 31),
        status: SubscriptionStatus.paused,
      ),
      _subscription(
        notificationId: 3,
        name: 'Canceled',
        nextRenewalDate: DateTime(2026, 12, 31),
        status: SubscriptionStatus.canceled,
      ),
      _subscription(
        notificationId: 4,
        name: 'Reminder Off',
        nextRenewalDate: DateTime(2026, 12, 31),
        reminderEnabled: false,
      ),
      _subscription(
        notificationId: 5,
        name: 'No Date',
        nextRenewalDate: null,
      ),
    ];

    final occurrences = ReminderScheduler.upcomingOccurrences(
      subscriptions: subscriptions,
      now: DateTime(2026, 12, 24, 12),
    );

    expect(
      occurrences.map((occurrence) => occurrence.subscription.name).toSet(),
      {'Active'},
    );
    expect(occurrences.every((occurrence) => occurrence.slot < 1000), isTrue);
  });

  test('builds detailed notification content with today and in-N-days wording', () {
    final now = DateTime(2026, 12, 24, 12);
    final inThreeDays = _subscription(
      notificationId: 11,
      name: 'Netflix',
      priceMinor: 1599,
      nextRenewalDate: DateTime(2026, 12, 31),
      reminderDaysBefore: 3,
    );
    final tomorrow = _subscription(
      notificationId: 12,
      name: 'Gym',
      priceMinor: 2500,
      nextRenewalDate: DateTime(2026, 12, 26),
      reminderDaysBefore: 1,
    );
    final today = _subscription(
      notificationId: 13,
      name: 'Cloud',
      priceMinor: 12000,
      nextRenewalDate: DateTime(2026, 12, 25),
      reminderDaysBefore: 0,
    );

    final scheduled = ReminderScheduler.buildSchedule(
      subscriptions: [inThreeDays, tomorrow, today],
      now: now,
      platform: ReminderPlatform.android,
      showDetails: true,
      currency: usd,
      localeName: 'en_US',
    );

    final netflix = scheduled.firstWhere((item) => item.id == 11000);
    expect(netflix.title, 'Netflix renews in 3 days');
    expect(
      netflix.body,
      r'$15.99 renews in 3 days on Dec 31, 2026.',
    );

    final gym = scheduled.firstWhere((item) => item.id == 12000);
    expect(gym.title, 'Gym renews in 1 day');
    expect(gym.body, r'$25.00 renews in 1 day on Dec 26, 2026.');

    final cloud = scheduled.firstWhere((item) => item.id == 13000);
    expect(cloud.title, 'Cloud renews today');
    expect(cloud.body, r'$120.00 renews today on Dec 25, 2026.');
  });

  test('formats detailed notification content for non-English locales', () {
    final subscription = _subscription(
      notificationId: 14,
      name: 'Netflix',
      priceMinor: 1599,
      nextRenewalDate: DateTime(2026, 12, 31),
      reminderDaysBefore: 3,
    );

    final scheduled = ReminderScheduler.buildSchedule(
      subscriptions: [subscription],
      now: DateTime(2026, 12, 24, 12),
      platform: ReminderPlatform.android,
      showDetails: true,
      currency: usd,
      localeName: 'de_DE',
    );

    expect(scheduled.first.title, 'Netflix renews in 3 days');
    expect(scheduled.first.body, contains('15,99'));
    expect(scheduled.first.body, contains('2026'));
    expect(scheduled.first.body, contains('Dez'));
  });

  test('uses generic notification content when details are off', () {
    final subscription = _subscription(
      notificationId: 9,
      name: 'Secret Service',
      priceMinor: 999,
      nextRenewalDate: DateTime(2026, 12, 31),
    );

    final scheduled = ReminderScheduler.buildSchedule(
      subscriptions: [subscription],
      now: DateTime(2026, 12, 24, 12),
      platform: ReminderPlatform.android,
      showDetails: false,
      currency: usd,
      localeName: 'en_US',
    );

    expect(scheduled.first.title, 'Upcoming subscription renewal');
    expect(scheduled.first.body, 'You have a subscription renewing soon.');
    expect(scheduled.first.title, isNot(contains('Secret')));
    expect(scheduled.first.body, isNot(contains(r'$9.99')));
    expect(scheduled.first.body, isNot(contains('Dec 31')));
  });

  test('excludes fire times beyond the 12-month horizon', () {
    final now = DateTime(2026, 12, 24, 12);
    final inside = _subscription(
      notificationId: 1,
      name: 'Inside',
      nextRenewalDate: DateTime(2027, 12, 24),
      cycle: BillingCycle.yearly,
      reminderDaysBefore: 0,
    );
    final outside = _subscription(
      notificationId: 2,
      name: 'Outside',
      nextRenewalDate: DateTime(2027, 12, 25),
      cycle: BillingCycle.yearly,
      reminderDaysBefore: 0,
    );

    final occurrences = ReminderScheduler.upcomingOccurrences(
      subscriptions: [inside, outside],
      now: now,
    );

    expect(
      occurrences.map((occurrence) => occurrence.subscription.name),
      ['Inside'],
    );
  });
}

Subscription _subscription({
  required int notificationId,
  required String name,
  int priceMinor = 1000,
  BillingCycle cycle = BillingCycle.monthly,
  DateTime? anchorDate,
  required DateTime? nextRenewalDate,
  bool reminderEnabled = true,
  int reminderDaysBefore = 3,
  SubscriptionStatus status = SubscriptionStatus.active,
}) {
  return Subscription(
    id: 'sub-$notificationId',
    name: name,
    priceMinor: priceMinor,
    billingCycle: cycle,
    anchorDate: anchorDate ?? nextRenewalDate ?? DateTime(2026, 12, 31),
    nextRenewalDate: nextRenewalDate,
    category: null,
    reminderEnabled: reminderEnabled,
    reminderDaysBefore: reminderDaysBefore,
    status: status,
    notes: null,
    notificationId: notificationId,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
  );
}
