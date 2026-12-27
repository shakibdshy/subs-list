import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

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

    // Mockup: counted status chips replace the Status dropdown.
    expect(find.text('All (3)'), findsOneWidget);
    expect(find.text('Active (1)'), findsOneWidget);
    expect(find.text('Paused (1)'), findsOneWidget);
    expect(find.text('Canceled (1)'), findsOneWidget);

    await _tapStatusChip(tester, 'active');
    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsNothing);
    expect(find.byKey(Key('subscription-row-${canceled.id}')), findsNothing);

    await _tapStatusChip(tester, 'paused');
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${active.id}')), findsNothing);

    await _tapStatusChip(tester, 'canceled');
    expect(find.byKey(Key('subscription-row-${canceled.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsNothing);

    await _tapStatusChip(tester, 'all');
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
      final older = await _seed(app, name: 'Older', category: 'entertainment');
      clock = clock.add(const Duration(minutes: 1));
      final newer = await _seed(app, name: 'Newer', category: 'Entertainment');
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
      final entries =
          [
              (name: 'Beta', id: beta.id),
              (name: 'Alpha', id: alpha.id),
              (name: 'Gamma', id: gamma.id),
            ].map((item) {
              final top = tester
                  .getTopLeft(find.byKey(Key('subscription-row-${item.id}')))
                  .dy;
              return (name: item.name, top: top);
            }).toList()
            ..sort((left, right) => left.top.compareTo(right.top));
      return entries.map((entry) => entry.name).join(',');
    }

    expect(order(), 'Beta,Alpha,Gamma');

    await _selectDropdown(tester, const Key('subscriptions-sort'), 'Name');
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
    expect(find.byKey(const Key('subscriptions-empty-state')), findsNothing);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsNothing);

    await tester.tap(find.byKey(const Key('subscriptions-clear-filters')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-no-results')), findsNothing);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
    final field = tester.widget<TextField>(searchField);
    expect(field.controller?.text, isEmpty);
  });

  testWidgets(
    'sorts by normalized Monthly Equivalent across mixed billing cycles',
    (tester) async {
      setTestViewport(tester, const Size(1000, 900));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      final yearly = await _seed(
        app,
        name: 'Yearly Big',
        priceMinor: 12000,
        cycle: BillingCycle.yearly,
        nextRenewalDate: DateTime(2026, 12, 31),
      );
      final weekly = await _seed(
        app,
        name: 'Weekly Small',
        priceMinor: 500,
        cycle: BillingCycle.weekly,
        nextRenewalDate: DateTime(2026, 12, 31),
      );
      final monthly = await _seed(
        app,
        name: 'Monthly Middle',
        priceMinor: 2000,
        cycle: BillingCycle.monthly,
        nextRenewalDate: DateTime(2026, 12, 31),
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);

      String order() {
        final entries =
            [
                (name: 'Yearly Big', id: yearly.id),
                (name: 'Weekly Small', id: weekly.id),
                (name: 'Monthly Middle', id: monthly.id),
              ].map((item) {
                final top = tester
                    .getTopLeft(find.byKey(Key('subscription-row-${item.id}')))
                    .dy;
                return (name: item.name, top: top);
              }).toList()
              ..sort((left, right) => left.top.compareTo(right.top));
        return entries.map((entry) => entry.name).join(',');
      }

      // Monthly equivalents: Monthly 2000, Yearly 1000, Weekly ~2167.
      await _selectDropdown(
        tester,
        const Key('subscriptions-sort'),
        'Monthly Equivalent',
      );
      expect(order(), 'Weekly Small,Monthly Middle,Yearly Big');
    },
  );

  testWidgets('clears Status and Category filters from the no-results state', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1000, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final active = await _seed(
      app,
      name: 'Active Entertainment',
      category: 'Entertainment',
    );
    final paused = await _seed(
      app,
      name: 'Paused Entertainment',
      category: 'Entertainment',
      status: SubscriptionStatus.paused,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    final categoryDropdown = find.byKey(
      const Key('subscriptions-category-filter'),
    );
    expect(_statusChipSelected(tester, 'all'), isTrue);
    expect(
      tester.widget<DropdownButton<String?>>(categoryDropdown).value,
      isNull,
    );

    await _tapStatusChip(tester, 'active');
    await _selectDropdown(
      tester,
      const Key('subscriptions-category-filter'),
      'Entertainment',
    );
    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsNothing);

    await _tapStatusChip(tester, 'canceled');
    expect(find.byKey(const Key('subscriptions-no-results')), findsOneWidget);

    await tester.tap(find.byKey(const Key('subscriptions-clear-filters')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-no-results')), findsNothing);
    expect(find.byKey(Key('subscription-row-${active.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${paused.id}')), findsOneWidget);
    expect(_statusChipSelected(tester, 'all'), isTrue);
    expect(
      tester.widget<DropdownButton<String?>>(categoryDropdown).value,
      isNull,
    );
  });

  testWidgets('drops a Category filter when that Category disappears', (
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
    await _selectDropdown(
      tester,
      const Key('subscriptions-category-filter'),
      'Entertainment',
    );
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);

    final repository = app.container.read(subscriptionRepositoryProvider);
    await repository.update(
      netflix.id,
      SubscriptionDraft(
        name: netflix.name,
        priceMinor: netflix.priceMinor,
        billingCycle: netflix.billingCycle,
        nextRenewalDate: netflix.nextRenewalDate,
        category: 'Utilities',
        reminderEnabled: netflix.reminderEnabled,
        reminderDaysBefore: netflix.reminderDaysBefore,
        notes: netflix.notes,
      ),
    );
    await tester.pumpAndSettle();

    final categoryDropdown = find.byKey(
      const Key('subscriptions-category-filter'),
    );
    expect(
      tester.widget<DropdownButton<String?>>(categoryDropdown).value,
      isNull,
    );

    final token = await _seed(app, name: 'Token', category: 'Entertainment');
    await tester.pumpAndSettle();

    expect(
      tester.widget<DropdownButton<String?>>(categoryDropdown).value,
      isNull,
    );
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${token.id}')), findsOneWidget);
  });

  testWidgets('operates search, filters, and sort at phone width', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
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
    final gym = await _seed(app, name: 'Gym', category: 'Health');

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    await tester.enterText(
      find.byKey(const Key('subscriptions-search')),
      'net',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
    expect(find.byKey(Key('subscription-row-${gym.id}')), findsNothing);

    await _tapStatusChip(tester, 'active');
    await _selectDropdown(tester, const Key('subscriptions-sort'), 'Name');
    expect(tester.takeException(), isNull);
    expect(find.byKey(Key('subscription-row-${netflix.id}')), findsOneWidget);
  });

  testWidgets('exposes labeled, 48dp filter controls', (tester) async {
    setTestViewport(tester, const Size(1000, 900));
    final semantics = tester.ensureSemantics();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);

    expect(find.bySemanticsLabel(RegExp('Status filter')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Category filter')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Sort filter')), findsOneWidget);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  String? category,
  String? notes,
  int priceMinor = 1000,
  BillingCycle cycle = BillingCycle.monthly,
  DateTime? nextRenewalDate,
  SubscriptionStatus status = SubscriptionStatus.active,
}) async {
  final repository = app.container.read(subscriptionRepositoryProvider);
  final created = await repository.create(
    SubscriptionDraft(
      name: name,
      priceMinor: priceMinor,
      billingCycle: cycle,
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
      find.descendant(of: navigationBar, matching: find.text('Subscriptions')),
    );
  } else {
    await tester.tap(
      find.descendant(of: navigationRail, matching: find.text('Subscriptions')),
    );
  }
  await tester.pumpAndSettle();
}

Future<void> _selectDropdown(WidgetTester tester, Key key, String label) async {
  await tester.tap(find.byKey(key));
  await tester.pumpAndSettle();
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

Future<void> _tapStatusChip(WidgetTester tester, String status) async {
  await tester.tap(find.byKey(Key('subscriptions-status-filter-$status')));
  await tester.pumpAndSettle();
}

/// A selected status chip wears the mockup's secondary-container tint.
bool _statusChipSelected(WidgetTester tester, String status) {
  final pill = tester.widget<Container>(
    find
        .descendant(
          of: find.byKey(Key('subscriptions-status-filter-$status')),
          matching: find.byType(Container),
        )
        .first,
  );
  return (pill.decoration! as BoxDecoration).color ==
      CalmPalette.light.secondaryContainer.withValues(alpha: 0.85);
}
