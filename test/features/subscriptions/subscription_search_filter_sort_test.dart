import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('searches name, Category, and notes case-insensitively', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1000, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final netflix = await _seed(
      app,
      name: 'Netflix',
      category: 'Entertainment',
      notes: 'Family plan',
    );
    final cloudBox = await _seed(
      app,
      name: 'Cloud Box',
      category: 'Utilities',
      notes: 'Backups',
    );
    final gym = await _seed(
      app,
      name: 'Gym',
      category: 'Health',
      notes: 'Morning sessions',
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    final searchField = find.byKey(const Key('subscriptions-search'));

    await tester.enterText(searchField, 'CLOUD');
    await tester.pumpAndSettle();
    expect(find.byKey(Key('subscription-row-${cloudBox.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsNothing);

    await tester.enterText(searchField, 'health');
    await tester.pumpAndSettle();
    expect(find.byKey(Key('subscription-row-${gym.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsNothing);

    await tester.enterText(searchField, 'FAMILY');
    await tester.pumpAndSettle();
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${cloudBox.id}')), findsNothing);
  });

  testWidgets('filters by each Status', (tester) async {
    setTestViewport(tester, const Size(1000, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final active = await _seed(app, name: 'Active One');
    final paused = await _seed(
      app,
      name: 'Paused One',
      status: SubscriptionStatus.paused,
    );
    final canceled = await _seed(
      app,
      name: 'Canceled One',
      status: SubscriptionStatus.canceled,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${canceled.id}')), findsOneWidget);

    await _selectDropdown(
      tester,
      const Key('subscriptions-status-filter'),
      'Active',
    );
    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsNothing);
    expect(find.byKey(Key('subscription-row-${canceled.id}')), findsNothing);

    await _selectDropdown(
      tester,
      const Key('subscriptions-status-filter'),
      'Paused',
    );
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${active.id}')), findsNothing);

    await _selectDropdown(
      tester,
      const Key('subscriptions-status-filter'),
      'Canceled',
    );
    expect(find.byKey(Key('subscription-row-${canceled.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsNothing);

    await _selectDropdown(
      tester,
      const Key('subscriptions-status-filter'),
      'All',
    );
    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsOneWidget);
  });

  testWidgets(
    'merges case variants in the Category filter using the latest casing',
    (tester) async {
      setTestViewport(tester, const Size(1000, 900));
      var clock = DateTime(2026, 12, 24, 12);
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
        now: () => clock,
      );
      final older = await _seed(
        app,
        name: 'Older',
        category: 'entertainment',
      );
      clock = clock.add(const Duration(minutes: 1));
      final newer = await _seed(
        app,
        name: 'Newer',
        category: 'Entertainment',
      );
      final utilities = await _seed(
        app,
        name: 'Utilities One',
        category: 'Utilities',
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);

      final dropdown = tester.widget<DropdownButton<String?>>(
        find.byKey(const Key('subscriptions-category-filter')),
      );
      final optionLabels = dropdown.items!
          .where((item) => item.value != null)
          .map((item) => (item.child as Text).data)
          .toList();
      expect(optionLabels, ['Entertainment', 'Utilities']);

      await _selectDropdown(
        tester,
        const Key('subscriptions-category-filter'),
        'Entertainment',
      );
      expect(find.byKey(Key('subscription-row-${older.id}')), findsOneWidget);
      expect(find.byKey(Key('subscription-row-${newer.id}')), findsOneWidget);
      expect(find.byKey(Key('subscription-row-${utilities.id}')), findsNothing);
    },
  );

  testWidgets('sorts by Next Renewal Date, name, and Monthly Equivalent', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1000, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final beta = await _seed(
      app,
      name: 'Beta',
      priceMinor: 3000,
      nextRenewalDate: DateTime(2026, 12, 31),
    );
    final alpha = await _seed(
      app,
      name: 'Alpha',
      priceMinor: 1000,
      nextRenewalDate: DateTime(2027, 1, 5),
    );
    final gamma = await _seed(
      app,
      name: 'Gamma',
      priceMinor: 2000,
      status: SubscriptionStatus.canceled,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    String order() {
      final entries = [
        (name: 'Beta', id: beta.id),
        (name: 'Alpha', id: alpha.id),
        (name: 'Gamma', id: gamma.id),
      ].map((item) {
        final top = tester
            .getTopLeft(find.byKey(Key('subscription-row-${item.id}')))
            .dy;
        return (name: item.name, top: top);
      }).toList()..sort((left, right) => left.top.compareTo(right.top));
      return entries.map((entry) => entry.name).join(',');
    }

    expect(order(), 'Beta,Alpha,Gamma');

    await _selectDropdown(
      tester,
      const Key('subscriptions-sort'),
      'Name',
    );
    expect(order(), 'Alpha,Beta,Gamma');

    await _selectDropdown(
      tester,
      const Key('subscriptions-sort'),
      'Monthly Equivalent',
    );
    expect(order(), 'Beta,Gamma,Alpha');

    await _selectDropdown(
      tester,
      const Key('subscriptions-sort'),
      'Next Renewal Date',
    );
    expect(order(), 'Beta,Alpha,Gamma');
  });

  testWidgets('shows a clearable no-results state distinct from empty state', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1000, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final netflix = await _seed(
      app,
      name: 'Netflix',
      category: 'Entertainment',
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    final searchField = find.byKey(const Key('subscriptions-search'));
    await tester.enterText(searchField, 'missing');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-no-results')), findsOneWidget);
    expect(
      find.byKey(const Key('subscriptions-empty-state')),
      findsNothing,
    );
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsNothing);

    await tester.tap(
      find.byKey(const Key('subscriptions-clear-filters')),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-no-results')), findsNothing);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
    final field = tester.widget<TextField>(searchField);
    expect(field.controller?.text, isEmpty);
  });
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  String? category,
  String? notes,
  int priceMinor = 1000,
  DateTime? nextRenewalDate,
  SubscriptionStatus status = SubscriptionStatus.active,
}) async {
  final repository = app.container.read(subscriptionRepositoryProvider);
  final created = await repository.create(
    SubscriptionDraft(
      name: name,
      priceMinor: priceMinor,
      billingCycle: BillingCycle.monthly,
      nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 31),
      category: category,
      reminderEnabled: true,
      reminderDaysBefore: 3,
      notes: notes,
    ),
  );

  return switch (status) {
    SubscriptionStatus.active => created,
    SubscriptionStatus.paused => repository.pause(created.id),
    SubscriptionStatus.canceled => repository.cancel(created.id),
  };
}

Future<void> _openSubscriptions(WidgetTester tester) async {
  final navigationBar = find.byType(NavigationBar);
  final navigationRail = find.byType(NavigationRail);
  if (navigationBar.evaluate().isNotEmpty) {
    await tester.tap(
      find.descendant(
        of: navigationBar,
        matching: find.text('Subscriptions'),
      ),
    );
  } else {
    await tester.tap(
      find.descendant(
        of: navigationRail,
        matching: find.text('Subscriptions'),
      ),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _selectDropdown(
  WidgetTester tester,
  Key key,
  String label,
) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}
