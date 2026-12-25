import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/renewal_calculator.dart';

void main() {
  DateTime normalize({
    required DateTime anchor,
    required BillingCycle cycle,
    required DateTime today,
  }) {
    return RenewalCalculator.normalizeNextRenewalDate(
      anchorDate: anchor,
      cycle: cycle,
      today: today,
    );
  }

  test('day and week cycles advance by exact days', () {
    const tenDays = BillingCycle(count: 10, unit: BillingCycleUnit.day);
    const twoWeeks = BillingCycle(count: 2, unit: BillingCycleUnit.week);

    expect(
      normalize(
        anchor: DateTime(2026, 1, 10),
        cycle: tenDays,
        today: DateTime(2026, 1, 10),
      ),
      DateTime(2026, 1, 10),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 10),
        cycle: tenDays,
        today: DateTime(2026, 1, 25),
      ),
      DateTime(2026, 1, 30),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 10),
        cycle: tenDays,
        today: DateTime(2026, 1, 31),
      ),
      DateTime(2026, 2, 9),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 1),
        cycle: twoWeeks,
        today: DateTime(2026, 1, 15),
      ),
      DateTime(2026, 1, 15),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 1),
        cycle: twoWeeks,
        today: DateTime(2026, 1, 16),
      ),
      DateTime(2026, 1, 29),
    );
  });

  test('month cycles clamp to month end and preserve the anchor day', () {
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 1, 31),
      ),
      DateTime(2026, 1, 31),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 2, 1),
      ),
      DateTime(2026, 2, 28),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 2, 28),
      ),
      DateTime(2026, 2, 28),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 3, 1),
      ),
      DateTime(2026, 3, 31),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 4, 1),
      ),
      DateTime(2026, 4, 30),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 5, 1),
      ),
      DateTime(2026, 5, 31),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 5, 31),
      ),
      DateTime(2026, 5, 31),
    );
  });

  test('month cycles handle leap years', () {
    expect(
      normalize(
        anchor: DateTime(2024, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2024, 2, 1),
      ),
      DateTime(2024, 2, 29),
    );
    expect(
      normalize(
        anchor: DateTime(2024, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2024, 2, 29),
      ),
      DateTime(2024, 2, 29),
    );
    expect(
      normalize(
        anchor: DateTime(2024, 1, 31),
        cycle: BillingCycle.monthly,
        today: DateTime(2024, 3, 1),
      ),
      DateTime(2024, 3, 31),
    );
  });

  test('year cycles clamp Feb 29 in non-leap years', () {
    expect(
      normalize(
        anchor: DateTime(2024, 2, 29),
        cycle: BillingCycle.yearly,
        today: DateTime(2025, 2, 28),
      ),
      DateTime(2025, 2, 28),
    );
    expect(
      normalize(
        anchor: DateTime(2024, 2, 29),
        cycle: BillingCycle.yearly,
        today: DateTime(2025, 3, 1),
      ),
      DateTime(2026, 2, 28),
    );
    expect(
      normalize(
        anchor: DateTime(2024, 2, 29),
        cycle: BillingCycle.yearly,
        today: DateTime(2028, 2, 28),
      ),
      DateTime(2028, 2, 29),
    );
    expect(
      normalize(
        anchor: DateTime(2024, 2, 29),
        cycle: BillingCycle.yearly,
        today: DateTime(2028, 3, 1),
      ),
      DateTime(2029, 2, 28),
    );
  });

  test('supports quarterly and custom month cycles', () {
    expect(
      normalize(
        anchor: DateTime(2026, 11, 30),
        cycle: BillingCycle.quarterly,
        today: DateTime(2026, 12, 1),
      ),
      DateTime(2027, 2, 28),
    );

    const fourMonths = BillingCycle(count: 4, unit: BillingCycleUnit.month);
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31),
        cycle: fourMonths,
        today: DateTime(2026, 2, 1),
      ),
      DateTime(2026, 5, 31),
    );
  });

  test('keeps future anchors and ignores time-of-day components', () {
    expect(
      normalize(
        anchor: DateTime(2027, 1, 10),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 12, 25),
      ),
      DateTime(2027, 1, 10),
    );
    expect(
      normalize(
        anchor: DateTime(2026, 1, 31, 23, 59),
        cycle: BillingCycle.monthly,
        today: DateTime(2026, 2, 28, 0, 1),
      ),
      DateTime(2026, 2, 28),
    );
  });
}
