import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_validation.dart';

void main() {
  group('name and notes validation', () {
    test('trims and validates Subscription names', () {
      expect(validateSubscriptionName('  Netflix  '), isNull);
      expect(normalizeName('  Netflix  '), 'Netflix');
      expect(validateSubscriptionName('   '), isNotNull);
      expect(validateSubscriptionName('a' * 100), isNull);
      expect(validateSubscriptionName('a' * 101), isNotNull);
    });

    test('validates and normalizes notes', () {
      expect(validateNotes('a' * 1000), isNull);
      expect(validateNotes('a' * 1001), isNotNull);
      expect(normalizeNotes('  '), isNull);
      expect(normalizeNotes('  Keep for work  '), 'Keep for work');
    });
  });

  group('strict locale price parsing', () {
    test('accepts locale decimals and strips currency symbols/codes', () {
      final usd = CurrencyCatalog.byCode('USD');

      expect(
        parsePriceInput(input: r'$9.99', currency: usd, localeName: 'en_US')
            .minorUnits,
        999,
      );
      expect(
        parsePriceInput(
          input: '9.99 USD',
          currency: usd,
          localeName: 'en_US',
        ).minorUnits,
        999,
      );
      expect(
        parsePriceInput(input: '9', currency: usd, localeName: 'en_US')
            .minorUnits,
        900,
      );
      expect(
        parsePriceInput(input: '0', currency: usd, localeName: 'en_US')
            .minorUnits,
        0,
      );
    });

    test('accepts comma decimal locales and rejects dot decimals', () {
      final eur = CurrencyCatalog.byCode('EUR');

      expect(
        parsePriceInput(input: '9,99', currency: eur, localeName: 'de_DE')
            .minorUnits,
        999,
      );
      expect(
        parsePriceInput(input: '€9,99', currency: eur, localeName: 'de_DE')
            .minorUnits,
        999,
      );
      expect(
        parsePriceInput(input: '9.99', currency: eur, localeName: 'de_DE')
            .isValid,
        isFalse,
      );
      expect(
        parsePriceInput(
          input: '€1.234,56',
          currency: eur,
          localeName: 'de_DE',
        ).isValid,
        isFalse,
      );
    });

    test('rejects thousands grouping, negative, and non-numeric input', () {
      final usd = CurrencyCatalog.byCode('USD');

      for (final input in ['1,234.56', '9,99', '-1', 'abc', r'$']) {
        expect(
          parsePriceInput(
            input: input,
            currency: usd,
            localeName: 'en_US',
          ).isValid,
          isFalse,
          reason: input,
        );
      }
    });

    test('enforces currency decimal precision and safe bounds', () {
      final usd = CurrencyCatalog.byCode('USD');
      final jpy = CurrencyCatalog.byCode('JPY');
      final kwd = CurrencyCatalog.byCode('KWD');

      expect(
        parsePriceInput(input: '9.999', currency: usd, localeName: 'en_US')
            .isValid,
        isFalse,
      );
      expect(
        parsePriceInput(input: '500', currency: jpy, localeName: 'ja_JP')
            .minorUnits,
        500,
      );
      expect(
        parsePriceInput(input: '500.5', currency: jpy, localeName: 'ja_JP')
            .isValid,
        isFalse,
      );
      expect(
        parsePriceInput(input: '¥500', currency: jpy, localeName: 'ja_JP')
            .minorUnits,
        500,
      );
      expect(
        parsePriceInput(input: '1.234', currency: kwd, localeName: 'en_US')
            .minorUnits,
        1234,
      );
      expect(
        parsePriceInput(
          input: '1000000000.00',
          currency: usd,
          localeName: 'en_US',
        ).isValid,
        isTrue,
      );
      expect(
        parsePriceInput(
          input: '1000000000.01',
          currency: usd,
          localeName: 'en_US',
        ).isValid,
        isFalse,
      );
    });
  });

  group('billing cycle and date validation', () {
    test('formats preset and custom Billing Cycle labels', () {
      expect(BillingCycle.weekly.label, 'Weekly');
      expect(BillingCycle.monthly.label, 'Monthly');
      expect(BillingCycle.quarterly.label, 'Quarterly');
      expect(BillingCycle.everySixMonths.label, 'Every 6 months');
      expect(BillingCycle.yearly.label, 'Yearly');
      expect(
        const BillingCycle(count: 2, unit: BillingCycleUnit.week).label,
        'Every 2 weeks',
      );
      expect(
        const BillingCycle(count: 1, unit: BillingCycleUnit.day).label,
        'Every day',
      );
      expect(
        const BillingCycle(count: 4, unit: BillingCycleUnit.month).label,
        'Every 4 months',
      );
      expect(
        const BillingCycle(count: 2, unit: BillingCycleUnit.year).label,
        'Every 2 years',
      );
    });

    test('validates custom cycle counts', () {
      expect(validateCycleCount(1), isNull);
      expect(validateCycleCount(10000), isNull);
      expect(validateCycleCount(0), isNotNull);
      expect(validateCycleCount(10001), isNotNull);
      expect(validateCycleCount(null), isNotNull);
      expect(isCustomBillingCycleUnitAllowed(BillingCycleUnit.month), isTrue);
      expect(isCustomBillingCycleUnitAllowed(BillingCycleUnit.year), isFalse);
    });

    test('requires a Next Renewal Date today or later', () {
      final today = DateTime(2026, 12, 24);

      expect(
        validateNextRenewalDate(date: DateTime(2026, 12, 24), today: today),
        isNull,
      );
      expect(
        validateNextRenewalDate(date: DateTime(2026, 12, 25), today: today),
        isNull,
      );
      expect(
        validateNextRenewalDate(date: DateTime(2026, 12, 23), today: today),
        isNotNull,
      );
      expect(validateNextRenewalDate(date: null, today: today), isNotNull);
    });
  });

  group('category normalization and grouping', () {
    test('trims and collapses whitespace', () {
      expect(normalizeCategory('  Streaming   Services  '), 'Streaming Services');
      expect(normalizeCategory('   '), isNull);
      expect(normalizeCategory(null), isNull);
      expect(categoryComparisonKey('Entertainment'), 'entertainment');
    });

    test('groups case variants using the most recently saved casing', () {
      final grouped = groupCategoryLabels([
        _subscription(category: 'entertainment', updatedAt: DateTime(2026, 1, 1)),
        _subscription(category: 'Utilities', updatedAt: DateTime(2026, 1, 2)),
        _subscription(category: 'Entertainment', updatedAt: DateTime(2026, 1, 3)),
        _subscription(
          category: '  ENTERTAINMENT  ',
          updatedAt: DateTime(2026, 1, 4),
        ),
      ]);

      expect(grouped, {
        'entertainment': 'ENTERTAINMENT',
        'utilities': 'Utilities',
      });
    });
  });
}

Subscription _subscription({
  required String? category,
  required DateTime updatedAt,
}) {
  return Subscription(
    id: 'id-$category-$updatedAt',
    name: 'Example',
    priceMinor: 999,
    billingCycle: BillingCycle.monthly,
    anchorDate: DateTime(2026, 1, 1),
    nextRenewalDate: DateTime(2026, 2, 1),
    category: category,
    reminderEnabled: true,
    reminderDaysBefore: 3,
    status: SubscriptionStatus.active,
    notes: null,
    notificationId: 1,
    createdAt: updatedAt,
    updatedAt: updatedAt,
  );
}
