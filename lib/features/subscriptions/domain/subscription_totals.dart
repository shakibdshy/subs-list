import 'package:subs_list/core/math/rational.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

abstract final class SubscriptionTotals {
  static Rational monthlyEquivalent(Subscription subscription) {
    return _monthlyEquivalent(
      subscription.priceMinor,
      subscription.billingCycle,
    );
  }

  static Rational yearlyEquivalent(Subscription subscription) {
    return _yearlyEquivalent(
      subscription.priceMinor,
      subscription.billingCycle,
    );
  }

  static int monthlyEquivalentMinor(Subscription subscription) {
    return monthlyEquivalent(subscription).roundToInt();
  }

  static int yearlyEquivalentMinor(Subscription subscription) {
    return yearlyEquivalent(subscription).roundToInt();
  }

  static int monthlyTotalMinor(Iterable<Subscription> subscriptions) {
    var total = Rational.fromInt(0);
    for (final subscription in subscriptions) {
      if (subscription.status != SubscriptionStatus.active) continue;
      total = total + monthlyEquivalent(subscription);
    }
    return total.roundToInt();
  }

  static int yearlyTotalMinor(Iterable<Subscription> subscriptions) {
    var total = Rational.fromInt(0);
    for (final subscription in subscriptions) {
      if (subscription.status != SubscriptionStatus.active) continue;
      total = total + yearlyEquivalent(subscription);
    }
    return total.roundToInt();
  }

  static Rational _monthlyEquivalent(int priceMinor, BillingCycle cycle) {
    final price = BigInt.from(priceMinor);
    final count = BigInt.from(cycle.count);

    return switch (cycle.unit) {
      BillingCycleUnit.day => Rational(
        price * BigInt.from(1461),
        BigInt.from(48) * count,
      ),
      BillingCycleUnit.week => Rational(
        price * BigInt.from(52),
        BigInt.from(12) * count,
      ),
      BillingCycleUnit.month => Rational(price, count),
      BillingCycleUnit.year => Rational(
        price,
        BigInt.from(12) * count,
      ),
    };
  }

  static Rational _yearlyEquivalent(int priceMinor, BillingCycle cycle) {
    final price = BigInt.from(priceMinor);
    final count = BigInt.from(cycle.count);

    return switch (cycle.unit) {
      BillingCycleUnit.day => Rational(
        price * BigInt.from(1461),
        BigInt.from(4) * count,
      ),
      BillingCycleUnit.week => Rational(price * BigInt.from(52), count),
      BillingCycleUnit.month => Rational(price * BigInt.from(12), count),
      BillingCycleUnit.year => Rational(price, count),
    };
  }
}
