import 'package:intl/number_symbols_data.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';

abstract final class SubscriptionLimits {
  static const maxNameLength = 100;
  static const maxNotesLength = 1000;
  static const minCycleCount = 1;
  static const maxCycleCount = 10000;
  static const maxPriceMinorUnits = 100000000000;
}

class PriceParseResult {
  const PriceParseResult.valid(this.minorUnits) : error = null;

  const PriceParseResult.invalid(this.error) : minorUnits = null;

  final int? minorUnits;
  final String? error;

  bool get isValid => error == null;
}

String? validateSubscriptionName(String? input) {
  final value = input?.trim() ?? '';
  if (value.isEmpty) return 'Name is required.';
  if (value.length > SubscriptionLimits.maxNameLength) {
    return 'Name must be ${SubscriptionLimits.maxNameLength} characters or fewer.';
  }
  return null;
}

String normalizeName(String input) => input.trim();

String? validateNotes(String? input) {
  final value = input?.trim() ?? '';
  if (value.length > SubscriptionLimits.maxNotesLength) {
    return 'Notes must be ${SubscriptionLimits.maxNotesLength} characters or fewer.';
  }
  return null;
}

String? normalizeNotes(String? input) {
  final value = input?.trim() ?? '';
  return value.isEmpty ? null : value;
}

String? normalizeCategory(String? input) {
  final value = input?.trim().replaceAll(RegExp(r'\s+'), ' ') ?? '';
  return value.isEmpty ? null : value;
}

String categoryComparisonKey(String? input) {
  return normalizeCategory(input)?.toLowerCase() ?? '';
}

Map<String, String> groupCategoryLabels(Iterable<Subscription> subscriptions) {
  final categorized = subscriptions
      .where((subscription) => subscription.category != null)
      .toList()
    ..sort((left, right) {
      final byUpdated = left.updatedAt.compareTo(right.updatedAt);
      if (byUpdated != 0) return byUpdated;
      return left.createdAt.compareTo(right.createdAt);
    });

  final grouped = <String, String>{};
  for (final subscription in categorized) {
    final label = normalizeCategory(subscription.category);
    if (label == null) continue;
    grouped[categoryComparisonKey(label)] = label;
  }
  return grouped;
}

String? validateCycleCount(int? count) {
  if (count == null) return 'Enter a Billing Cycle count.';
  if (count < SubscriptionLimits.minCycleCount ||
      count > SubscriptionLimits.maxCycleCount) {
    return 'Enter a number between ${SubscriptionLimits.minCycleCount} and '
        '${SubscriptionLimits.maxCycleCount}.';
  }
  return null;
}

String? validateNextRenewalDate({
  required DateTime? date,
  required DateTime today,
}) {
  if (date == null) return 'Next Renewal Date is required.';
  if (dateOnly(date).isBefore(dateOnly(today))) {
    return 'Next Renewal Date must be today or later.';
  }
  return null;
}

String decimalSeparatorForLocale(String localeName) {
  final normalized = localeName.trim().replaceAll('-', '_');
  if (normalized.isEmpty) return '.';

  final languageCode = normalized.split('_').first;
  final symbols =
      numberFormatSymbols[normalized] ?? numberFormatSymbols[languageCode];
  return symbols?.DECIMAL_SEP ?? '.';
}

PriceParseResult parsePriceInput({
  required String input,
  required Currency currency,
  required String localeName,
}) {
  var value = input.trim();
  if (value.isEmpty) return const PriceParseResult.invalid('Price is required.');

  value = value.replaceAll(RegExp(r'\s+'), '');

  final codePattern = RegExp(
    RegExp.escape(currency.code),
    caseSensitive: false,
  );
  value = value.replaceAll(codePattern, '');
  for (final symbol in _currencySymbolsFor(currency)) {
    value = value.replaceAll(symbol, '');
  }

  if (value.isEmpty) {
    return const PriceParseResult.invalid('Enter a valid price.');
  }

  final decimalSeparator = decimalSeparatorForLocale(localeName);
  final escapedSeparator = RegExp.escape(decimalSeparator);
  final pattern = RegExp(
    r'^\d+(?:' + escapedSeparator + r'\d+)?$',
  );
  if (!pattern.hasMatch(value)) {
    return const PriceParseResult.invalid(
      'Enter a valid price without thousands separators.',
    );
  }

  final parts = value.split(decimalSeparator);
  final whole = parts.first;
  final fraction = parts.length == 2 ? parts[1] : '';

  if (fraction.length > currency.decimalDigits) {
    return PriceParseResult.invalid(
      'Use at most ${currency.decimalDigits} decimal places for '
      '${currency.code}.',
    );
  }

  final paddedFraction = fraction.padRight(currency.decimalDigits, '0');
  final digits = '$whole$paddedFraction';
  final minorUnits = int.tryParse(digits);

  if (minorUnits == null ||
      minorUnits < 0 ||
      minorUnits > SubscriptionLimits.maxPriceMinorUnits) {
    return const PriceParseResult.invalid('Enter a smaller price.');
  }

  return PriceParseResult.valid(minorUnits);
}

Set<String> _currencySymbolsFor(Currency currency) {
  return {
    if (currency.symbol.trim().isNotEmpty) currency.symbol.trim(),
    r'$',
    '€',
    '£',
    '¥',
    '₹',
    '₩',
    '₽',
    '₺',
    '₴',
    '₦',
    '₱',
    '₫',
    '฿',
    '₪',
  };
}

void validateSubscriptionDraft(
  SubscriptionDraft draft, {
  required DateTime today,
}) {
  String? error;
  error ??= validateSubscriptionName(draft.name);
  if (draft.priceMinor < 0 ||
      draft.priceMinor > SubscriptionLimits.maxPriceMinorUnits) {
    error ??= 'Enter a smaller price.';
  }
  error ??= validateCycleCount(draft.billingCycle.count);
  if (draft.status != SubscriptionStatus.canceled) {
    error ??= validateNextRenewalDate(
      date: draft.nextRenewalDate,
      today: today,
    );
  }
  if (draft.reminderDaysBefore < SettingsDefaults.minReminderDays ||
      draft.reminderDaysBefore > SettingsDefaults.maxReminderDays) {
    error ??=
        'Reminder Lead Time must be between '
        '${SettingsDefaults.minReminderDays} and '
        '${SettingsDefaults.maxReminderDays} days.';
  }
  error ??= validateNotes(draft.notes);

  if (error != null) throw ArgumentError(error);
}

bool isCustomBillingCycleUnitAllowed(BillingCycleUnit unit) {
  return unit == BillingCycleUnit.day ||
      unit == BillingCycleUnit.week ||
      unit == BillingCycleUnit.month;
}
