import 'dart:math' as math;

import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';

abstract final class RenewalCalculator {
  static DateTime normalizeNextRenewalDate({
    required DateTime anchorDate,
    required BillingCycle cycle,
    required DateTime today,
  }) {
    final anchor = dateOnly(anchorDate);
    final todayDate = dateOnly(today);

    if (!anchor.isBefore(todayDate)) return anchor;

    switch (cycle.unit) {
      case BillingCycleUnit.day:
      case BillingCycleUnit.week:
        final periodDays =
            cycle.count * (cycle.unit == BillingCycleUnit.week ? 7 : 1);
        final anchorUtc = DateTime.utc(anchor.year, anchor.month, anchor.day);
        final todayUtc = DateTime.utc(
          todayDate.year,
          todayDate.month,
          todayDate.day,
        );
        final daysSinceAnchor = todayUtc.difference(anchorUtc).inDays;
        final periods = (daysSinceAnchor + periodDays - 1) ~/ periodDays;
        return DateTime(
          anchor.year,
          anchor.month,
          anchor.day + periods * periodDays,
        );

      case BillingCycleUnit.month:
        final monthsDiff =
            (todayDate.year - anchor.year) * 12 +
            (todayDate.month - anchor.month);
        var periods = monthsDiff <= 0 ? 0 : monthsDiff ~/ cycle.count;
        var occurrence = _addMonths(anchor, periods * cycle.count);
        while (occurrence.isBefore(todayDate)) {
          periods++;
          occurrence = _addMonths(anchor, periods * cycle.count);
        }
        return occurrence;

      case BillingCycleUnit.year:
        final yearsDiff = todayDate.year - anchor.year;
        var periods = yearsDiff <= 0 ? 0 : yearsDiff ~/ cycle.count;
        var occurrence = _addMonths(anchor, periods * cycle.count * 12);
        while (occurrence.isBefore(todayDate)) {
          periods++;
          occurrence = _addMonths(anchor, periods * cycle.count * 12);
        }
        return occurrence;
    }
  }

  static DateTime _addMonths(DateTime anchor, int monthsToAdd) {
    final totalMonths =
        anchor.year * 12 + (anchor.month - 1) + monthsToAdd;
    final year = totalMonths ~/ 12;
    final month = totalMonths % 12 + 1;
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    final day = math.min(anchor.day, lastDayOfMonth);
    return DateTime(year, month, day);
  }
}
