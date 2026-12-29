enum BillingCycleUnit {
  day,
  week,
  month,
  year;

  static BillingCycleUnit fromName(String value) {
    return BillingCycleUnit.values.firstWhere((unit) => unit.name == value);
  }

  String get pluralLabel => switch (this) {
    BillingCycleUnit.day => 'Days',
    BillingCycleUnit.week => 'Weeks',
    BillingCycleUnit.month => 'Months',
    BillingCycleUnit.year => 'Years',
  };
}

enum BillingCyclePreset {
  weekly,
  monthly,
  quarterly,
  everySixMonths,
  yearly,
  custom;

  String get label => switch (this) {
    BillingCyclePreset.weekly => BillingCycle.weekly.label,
    BillingCyclePreset.monthly => BillingCycle.monthly.label,
    BillingCyclePreset.quarterly => BillingCycle.quarterly.label,
    BillingCyclePreset.everySixMonths => BillingCycle.everySixMonths.label,
    BillingCyclePreset.yearly => BillingCycle.yearly.label,
    BillingCyclePreset.custom => 'Custom',
  };

  BillingCycle? get cycle => switch (this) {
    BillingCyclePreset.weekly => BillingCycle.weekly,
    BillingCyclePreset.monthly => BillingCycle.monthly,
    BillingCyclePreset.quarterly => BillingCycle.quarterly,
    BillingCyclePreset.everySixMonths => BillingCycle.everySixMonths,
    BillingCyclePreset.yearly => BillingCycle.yearly,
    BillingCyclePreset.custom => null,
  };
}

class BillingCycle {
  const BillingCycle({required this.count, required this.unit});

  final int count;
  final BillingCycleUnit unit;

  static const weekly = BillingCycle(count: 1, unit: BillingCycleUnit.week);
  static const monthly = BillingCycle(count: 1, unit: BillingCycleUnit.month);
  static const quarterly = BillingCycle(count: 3, unit: BillingCycleUnit.month);
  static const everySixMonths = BillingCycle(
    count: 6,
    unit: BillingCycleUnit.month,
  );
  static const yearly = BillingCycle(count: 1, unit: BillingCycleUnit.year);

  String get label {
    if (unit == BillingCycleUnit.week && count == 1) return 'Weekly';
    if (unit == BillingCycleUnit.month && count == 1) return 'Monthly';
    if (unit == BillingCycleUnit.month && count == 3) return 'Quarterly';
    if (unit == BillingCycleUnit.month && count == 6) {
      return 'Every 6 months';
    }
    if (unit == BillingCycleUnit.year && count == 1) return 'Yearly';

    final unitLabel = switch (unit) {
      BillingCycleUnit.day => 'day',
      BillingCycleUnit.week => 'week',
      BillingCycleUnit.month => 'month',
      BillingCycleUnit.year => 'year',
    };

    if (count == 1) return 'Every $unitLabel';
    return 'Every $count ${unitLabel}s';
  }

  /// Abbreviated cycle for a price suffix: "mo", "yr", "6 mo".
  String get shortLabel {
    final unitLabel = switch (unit) {
      BillingCycleUnit.day => 'day',
      BillingCycleUnit.week => 'wk',
      BillingCycleUnit.month => 'mo',
      BillingCycleUnit.year => 'yr',
    };
    return count == 1 ? unitLabel : '$count $unitLabel';
  }

  /// Cycles are a value: rows read from the database never share identity
  /// with the presets, so compare the schedule itself.
  @override
  bool operator ==(Object other) =>
      other is BillingCycle && other.count == count && other.unit == unit;

  @override
  int get hashCode => Object.hash(count, unit);
}
