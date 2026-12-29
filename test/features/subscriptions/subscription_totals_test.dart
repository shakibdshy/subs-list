import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_totals.dart';

void main() {
  group('Monthly and Yearly Equivalents', () {
    test('calculates preset Billing Cycles', () {
      expect(_monthly(_sub(priceMinor: 999, cycle: BillingCycle.monthly)), 999);
      expect(
        _yearly(_sub(priceMinor: 999, cycle: BillingCycle.monthly)),
        11988,
      );
      expect(_monthly(_sub(priceMinor: 12000, cycle: BillingCycle.yearly)), 1000);
      expect(
        _yearly(_sub(priceMinor: 12000, cycle: BillingCycle.yearly)),
        12000,
      );
      expect(_monthly(_sub(priceMinor: 1000, cycle: BillingCycle.weekly)), 4333);
      expect(_yearly(_sub(priceMinor: 1000, cycle: BillingCycle.weekly)), 52000);
      expect(
        _monthly(_sub(priceMinor: 3000, cycle: BillingCycle.quarterly)),
        1000,
      );
      expect(
        _yearly(_sub(priceMinor: 3000, cycle: BillingCycle.quarterly)),
        12000,
      );
      expect(
        _monthly(_sub(priceMinor: 6000, cycle: BillingCycle.everySixMonths)),
        1000,
      );
      expect(
        _yearly(_sub(priceMinor: 6000, cycle: BillingCycle.everySixMonths)),
        12000,
      );
    });

    test('calculates custom day, week, month, and year cycles', () {
      const tenDays = BillingCycle(count: 10, unit: BillingCycleUnit.day);
      expect(_monthly(_sub(priceMinor: 1000, cycle: tenDays)), 3044);
      expect(_yearly(_sub(priceMinor: 1000, cycle: tenDays)), 36525);

      const twoWeeks = BillingCycle(count: 2, unit: BillingCycleUnit.week);
      expect(_monthly(_sub(priceMinor: 1000, cycle: twoWeeks)), 2167);
      expect(_yearly(_sub(priceMinor: 1000, cycle: twoWeeks)), 26000);

      const fourMonths = BillingCycle(count: 4, unit: BillingCycleUnit.month);
      expect(_monthly(_sub(priceMinor: 1000, cycle: fourMonths)), 250);
      expect(_yearly(_sub(priceMinor: 1000, cycle: fourMonths)), 3000);

      const twoYears = BillingCycle(count: 2, unit: BillingCycleUnit.year);
      expect(_monthly(_sub(priceMinor: 24000, cycle: twoYears)), 1000);
      expect(_yearly(_sub(priceMinor: 24000, cycle: twoYears)), 12000);
    });

    test('zero-price Subscriptions contribute zero', () {
      final zero = _sub(priceMinor: 0, cycle: BillingCycle.monthly);
      expect(_monthly(zero), 0);
      expect(_yearly(zero), 0);
      expect(SubscriptionTotals.monthlyTotalMinor([zero]), 0);
      expect(SubscriptionTotals.yearlyTotalMinor([zero]), 0);
    });
  });

  group('totals', () {
    test('sums only Active Subscriptions', () {
      final subscriptions = [
        _sub(
          id: 'active-monthly',
          priceMinor: 1000,
          cycle: BillingCycle.monthly,
        ),
        _sub(
          id: 'active-yearly',
          priceMinor: 12000,
          cycle: BillingCycle.yearly,
        ),
        _sub(
          id: 'paused',
          priceMinor: 9999,
          cycle: BillingCycle.monthly,
          status: SubscriptionStatus.paused,
        ),
        _sub(
          id: 'canceled',
          priceMinor: 9999,
          cycle: BillingCycle.monthly,
          status: SubscriptionStatus.canceled,
        ),
      ];

      expect(SubscriptionTotals.monthlyTotalMinor(subscriptions), 2000);
      expect(SubscriptionTotals.yearlyTotalMinor(subscriptions), 24000);
    });

    test('sums exact rationals before rounding the total', () {
      final weekly = BillingCycle.weekly;
      final first = _sub(id: 'one', priceMinor: 1, cycle: weekly);
      final second = _sub(id: 'two', priceMinor: 1, cycle: weekly);

      expect(SubscriptionTotals.monthlyEquivalentMinor(first), 4);
      expect(SubscriptionTotals.monthlyEquivalentMinor(second), 4);
      expect(SubscriptionTotals.monthlyTotalMinor([first, second]), 9);
    });

    test('mixes fractional cycles and rounds yearly totals before display', () {
      const tenDays = BillingCycle(count: 10, unit: BillingCycleUnit.day);
      final dayCycle = _sub(id: 'day', priceMinor: 1, cycle: tenDays);
      final weeklyOne = _sub(
        id: 'week-one',
        priceMinor: 1,
        cycle: BillingCycle.weekly,
      );
      final weeklyTwo = _sub(
        id: 'week-two',
        priceMinor: 1,
        cycle: BillingCycle.weekly,
      );

      expect(SubscriptionTotals.monthlyEquivalentMinor(dayCycle), 3);
      expect(SubscriptionTotals.monthlyTotalMinor([
        dayCycle,
        weeklyOne,
        weeklyTwo,
      ]), 12);

      final yearlyOne = _sub(id: 'year-one', priceMinor: 1, cycle: tenDays);
      final yearlyTwo = _sub(id: 'year-two', priceMinor: 1, cycle: tenDays);
      expect(SubscriptionTotals.yearlyEquivalentMinor(yearlyOne), 37);
      expect(
        SubscriptionTotals.yearlyTotalMinor([yearlyOne, yearlyTwo]),
        73,
      );
    });
  });

  group('Due Soon', () {
    final subscription = _sub(
      nextRenewalDate: DateTime(2026, 12, 31),
      reminderDaysBefore: 3,
    );

    test('covers the lead-time window through the renewal date inclusive', () {
      expect(
        RenewalCalculator.isDueSoon(
          subscription: subscription,
          today: DateTime(2026, 12, 27),
        ),
        isFalse,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: subscription,
          today: DateTime(2026, 12, 28),
        ),
        isTrue,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: subscription,
          today: DateTime(2026, 12, 30),
        ),
        isTrue,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: subscription,
          today: DateTime(2026, 12, 31, 23, 59),
        ),
        isTrue,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: subscription,
          today: DateTime(2027, 1, 1),
        ),
        isFalse,
      );
    });

    test('respects disabled reminders, zero lead time, and missing dates', () {
      expect(
        RenewalCalculator.isDueSoon(
          subscription: _sub(
            nextRenewalDate: DateTime(2026, 12, 31),
            status: SubscriptionStatus.paused,
          ),
          today: DateTime(2026, 12, 31),
        ),
        isFalse,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: _sub(
            nextRenewalDate: DateTime(2026, 12, 31),
            reminderEnabled: false,
          ),
          today: DateTime(2026, 12, 31),
        ),
        isFalse,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: _sub(
            nextRenewalDate: DateTime(2026, 12, 31),
            reminderDaysBefore: 0,
          ),
          today: DateTime(2026, 12, 30),
        ),
        isFalse,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: _sub(
            nextRenewalDate: DateTime(2026, 12, 31),
            reminderDaysBefore: 0,
          ),
          today: DateTime(2026, 12, 31),
        ),
        isTrue,
      );
      expect(
        RenewalCalculator.isDueSoon(
          subscription: _sub().copyWith(clearNextRenewalDate: true),
          today: DateTime(2026, 12, 31),
        ),
        isFalse,
      );
    });
  });
}

int _monthly(Subscription subscription) {
  return SubscriptionTotals.monthlyEquivalentMinor(subscription);
}

int _yearly(Subscription subscription) {
  return SubscriptionTotals.yearlyEquivalentMinor(subscription);
}

Subscription _sub({
  String id = 'id',
  int priceMinor = 1000,
  BillingCycle cycle = BillingCycle.monthly,
  SubscriptionStatus status = SubscriptionStatus.active,
  DateTime? nextRenewalDate,
  bool reminderEnabled = true,
  int reminderDaysBefore = 3,
}) {
  return Subscription(
    id: id,
    name: id,
    priceMinor: priceMinor,
    billingCycle: cycle,
    anchorDate: nextRenewalDate ?? DateTime(2026, 12, 31),
    nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 31),
    category: null,
    reminderEnabled: reminderEnabled,
    reminderDaysBefore: reminderDaysBefore,
    status: status,
    notes: null,
    notificationId: 1,
    createdAt: DateTime(2026, 12, 1),
    updatedAt: DateTime(2026, 12, 1),
  );
}
