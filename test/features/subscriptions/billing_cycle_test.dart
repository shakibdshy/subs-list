import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';

void main() {
  test('shortLabel abbreviates the cycle for a price suffix', () {
    // Mockup: "$14.99 / mo", "$179.88 / yr".
    expect(BillingCycle.monthly.shortLabel, 'mo');
    expect(BillingCycle.yearly.shortLabel, 'yr');
    expect(BillingCycle.weekly.shortLabel, 'wk');
    expect(BillingCycle.quarterly.shortLabel, '3 mo');
    expect(BillingCycle.everySixMonths.shortLabel, '6 mo');
    expect(
      const BillingCycle(count: 2, unit: BillingCycleUnit.week).shortLabel,
      '2 wk',
    );
    expect(
      const BillingCycle(count: 10, unit: BillingCycleUnit.day).shortLabel,
      '10 day',
    );
  });

  test('cycles with the same schedule are equal', () {
    // A row read from the database is a fresh instance.
    const stored = BillingCycle(count: 1, unit: BillingCycleUnit.month);
    expect(stored, BillingCycle.monthly);
    expect(BillingCycle.quarterly, isNot(BillingCycle.monthly));
    expect(
      const BillingCycle(count: 3, unit: BillingCycleUnit.month),
      BillingCycle.quarterly,
    );
  });
}
