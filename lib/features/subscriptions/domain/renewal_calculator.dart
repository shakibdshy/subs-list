import 'dart:math' as math;

import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

class ResolvedSchedule {
  const ResolvedSchedule({
    required this.anchorDate,
    required this.nextRenewalDate,
  });

  final DateTime anchorDate;
  final DateTime? nextRenewalDate;
}

abstract final class RenewalCalculator {
  static bool isDueSoon({
    required Subscription subscription,
    required DateTime today,
  }) {
    if (subscription.status != SubscriptionStatus.active) return false;
    if (!subscription.reminderEnabled) return false;
    final next = subscription.nextRenewalDate;
    if (next == null) return false;

    final nextDate = dateOnly(next);
    final todayDate = dateOnly(today);
    final windowStart = DateTime(
      nextDate.year,
      nextDate.month,
      nextDate.day - subscription.reminderDaysBefore,
    );

    return !todayDate.isBefore(windowStart) && !todayDate.isAfter(nextDate);
  }

  static ResolvedSchedule resolveScheduleForUpdate({
    required Subscription existing,
    required BillingCycle cycle,
    required DateTime? nextRenewalDate,
    required SubscriptionStatus status,
    required DateTime today,
  }) {
    if (status == SubscriptionStatus.canceled) {
      return ResolvedSchedule(
        anchorDate: existing.anchorDate,
        nextRenewalDate: null,
      );
    }

    final requestedNext = dateOnly(nextRenewalDate!);
    final existingNext = existing.nextRenewalDate;
    final cycleChanged =
        cycle.count != existing.billingCycle.count ||
        cycle.unit != existing.billingCycle.unit;
    final dateChanged =
        existingNext == null || dateOnly(existingNext) != requestedNext;
    final reactivating = existing.status == SubscriptionStatus.canceled;

    final scheduleAnchor = cycleChanged || dateChanged || reactivating
        ? requestedNext
        : existing.anchorDate;
    final normalized = normalizeNextRenewalDate(
      anchorDate: scheduleAnchor,
      cycle: cycle,
      today: dateOnly(today),
    );

    return ResolvedSchedule(
      anchorDate: scheduleAnchor,
      nextRenewalDate: normalized,
    );
  }

  static List<DateTime> upcomingRenewalDatesInRange({
    required DateTime anchorDate,
    required BillingCycle cycle,
    required DateTime start,
    required DateTime end,
  }) {
    final anchor = dateOnly(anchorDate);
    final startDate = dateOnly(start);
    final endDate = dateOnly(end);
    if (endDate.isBefore(startDate)) return const [];

    final dates = <DateTime>[];
    switch (cycle.unit) {
      case BillingCycleUnit.day:
      case BillingCycleUnit.week:
        final periodDays =
            cycle.count * (cycle.unit == BillingCycleUnit.week ? 7 : 1);
        int index;
        if (!anchor.isBefore(startDate)) {
          index = 0;
        } else {
          final anchorUtc = DateTime.utc(
            anchor.year,
            anchor.month,
            anchor.day,
          );
          final startUtc = DateTime.utc(
            startDate.year,
            startDate.month,
            startDate.day,
          );
          final daysSinceAnchor = startUtc.difference(anchorUtc).inDays;
          index = (daysSinceAnchor + periodDays - 1) ~/ periodDays;
        }

        for (var i = index; ; i++) {
          final occurrence = DateTime(
            anchor.year,
            anchor.month,
            anchor.day + i * periodDays,
          );
          if (occurrence.isAfter(endDate)) break;
          if (!occurrence.isBefore(startDate)) dates.add(occurrence);
        }

      case BillingCycleUnit.month:
      case BillingCycleUnit.year:
        final stepMonths = cycle.unit == BillingCycleUnit.year
            ? cycle.count * 12
            : cycle.count;
        var index = 0;
        if (anchor.isBefore(startDate)) {
          final monthsDiff =
              (startDate.year - anchor.year) * 12 +
              (startDate.month - anchor.month);
          index = monthsDiff <= 0 ? 0 : monthsDiff ~/ stepMonths;
        }

        var occurrence = _addMonths(anchor, index * stepMonths);
        while (occurrence.isBefore(startDate)) {
          index++;
          occurrence = _addMonths(anchor, index * stepMonths);
        }
        while (!occurrence.isAfter(endDate)) {
          dates.add(occurrence);
          index++;
          occurrence = _addMonths(anchor, index * stepMonths);
        }
    }

    return dates;
  }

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
