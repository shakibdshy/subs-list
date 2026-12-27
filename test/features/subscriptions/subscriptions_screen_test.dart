import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/domain/subscription_status.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics: the toolbar and rows rely on pills fitting a line.
  setUpAll(loadBundledFonts);

  Future<({Subscription netflix, Subscription paused, Subscription canceled})>
  pumpList(WidgetTester tester, {required Size viewport}) async {
    setTestViewport(tester, viewport);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    // Today is 2026-12-24 and reminders lead by three days, so Netflix
    // renews inside the Due Soon window.
    final netflix = await _seed(
      app,
      name: 'Netflix Standard',
      priceMinor: 1549,
      nextRenewalDate: DateTime(2026, 12, 26),
    );
    await _seed(
      app,
      name: 'Spotify Duo',
      priceMinor: 1499,
      nextRenewalDate: DateTime(2026, 12, 28),
    );
    final paused = await _seed(
      app,
      name: 'Paused Gym',
      priceMinor: 2000,
      nextRenewalDate: DateTime(2027, 1, 5),
      status: SubscriptionStatus.paused,
    );
    final canceled = await _seed(
      app,
      name: 'Old Mag',
      priceMinor: 300,
      nextRenewalDate: DateTime(2027, 1, 5),
      status: SubscriptionStatus.canceled,
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    return (netflix: netflix, paused: paused, canceled: canceled);
  }

  Finder rowOf(Subscription subscription) =>
      find.byKey(Key('subscription-row-${subscription.id}'));

  Finder chip(String status) =>
      find.byKey(Key('subscriptions-status-filter-$status'));

  testWidgets('phone list shows counted status chips that filter', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final seeded = await pumpList(tester, viewport: const Size(390, 844));

    // Mockup: "All (8)", "Active (6)", "Paused (1)", "Canceled (1)".
    for (final label in [
      'All (4)',
      'Active (2)',
      'Paused (1)',
      'Canceled (1)',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    expect(_chipFill(tester, chip('all')), _selectedChipFill);
    expect(find.bySemanticsLabel(RegExp('Status filter')), findsOneWidget);

    await tester.tap(chip('paused'));
    await tester.pumpAndSettle();
    expect(rowOf(seeded.paused), findsOneWidget);
    expect(rowOf(seeded.netflix), findsNothing);
    expect(_chipFill(tester, chip('paused')), _selectedChipFill);
    expect(_chipFill(tester, chip('all')), isNot(_selectedChipFill));
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('search shows the mockup placeholder under its label', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpList(tester, viewport: const Size(390, 844));

    expect(find.text('Search name, category, or notes...'), findsOneWidget);
    expect(find.text('Search Subscriptions'), findsNothing);
    expect(find.bySemanticsLabel('Search Subscriptions'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('phone rows are compact like the mockup', (tester) async {
    final seeded = await pumpList(tester, viewport: const Size(390, 844));
    final row = rowOf(seeded.netflix);

    expect(_textIn(row, 'Netflix Standard'), findsOneWidget);
    expect(_textIn(row, 'Due Soon'), findsOneWidget);
    // Mockup: "Dec 27, 2026 · Entertainment", then the price and status.
    expect(_textIn(row, 'Dec 26, 2026 · Entertainment'), findsOneWidget);
    expect(_textIn(row, r'$15.49 / mo'), findsOneWidget);
    expect(_textIn(row, 'Active'), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.textContaining('Monthly')),
      findsNothing,
    );
    expect(
      find.descendant(of: row, matching: find.byType(CategoryBadge)),
      findsNothing,
    );
    expect(tester.widget<GlassCard>(row).radius, 16);
    // Mockup: `font-title text-title-md` for the name, not a headline.
    expect(_styleIn(tester, row, 'Netflix Standard').fontFamily, isNot('Jost'));
    expect(_styleIn(tester, row, 'Netflix Standard').fontSize, 16);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop toolbar and rows match the mockup', (tester) async {
    final semantics = tester.ensureSemantics();
    final seeded = await pumpList(tester, viewport: const Size(1280, 900));
    final row = rowOf(seeded.netflix);

    expect(
      find.text('4 tracked · 2 Active, 1 Paused, 1 Canceled'),
      findsOneWidget,
    );
    // Mockup: "Sort: Next renewal date" on the closed select.
    expect(find.text('Sort: Next Renewal Date'), findsOneWidget);
    expect(find.text('Category: All'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Category filter')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Sort filter')), findsOneWidget);
    expect(find.text('All (4)'), findsOneWidget);

    expect(
      find.descendant(of: row, matching: find.byType(CategoryBadge)),
      findsOneWidget,
    );
    expect(_textIn(row, 'Next Renewal Date: Dec 26, 2026'), findsOneWidget);
    expect(_textIn(row, r'$15.49 / mo'), findsOneWidget);
    expect(_textIn(row, r'$15.49 Monthly Equivalent'), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.byType(StatusBadge)),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('desktop rows for inactive Subscriptions follow the mockup', (
    tester,
  ) async {
    final seeded = await pumpList(tester, viewport: const Size(1280, 900));
    final paused = rowOf(seeded.paused);
    final canceled = rowOf(seeded.canceled);

    // Mockup: "Next Renewal Date: Jan 15, 2027 (excluded from totals)", and
    // a Paused row carries no Monthly Equivalent.
    expect(
      _textIn(paused, 'Next Renewal Date: Jan 5, 2027 (excluded from totals)'),
      findsOneWidget,
    );
    expect(
      find.descendant(of: paused, matching: find.textContaining('Monthly')),
      findsNothing,
    );
    // Mockup: a Canceled row reads "Ended".
    expect(_textIn(canceled, 'Ended'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

final _selectedChipFill = CalmPalette.light.secondaryContainer.withValues(
  alpha: 0.85,
);

Color _chipFill(WidgetTester tester, Finder chip) {
  final pill = tester.widget<Container>(
    find.descendant(of: chip, matching: find.byType(Container)).first,
  );
  return (pill.decoration! as BoxDecoration).color!;
}

Finder _textIn(Finder row, String text) {
  return find.descendant(of: row, matching: find.text(text));
}

TextStyle _styleIn(WidgetTester tester, Finder row, String text) {
  return tester.widget<Text>(_textIn(row, text)).style!;
}

Future<void> _openSubscriptions(WidgetTester tester) async {
  final navigationBar = find.byType(NavigationBar);
  final navigationRail = find.byType(NavigationRail);
  final target = navigationBar.evaluate().isNotEmpty
      ? find.descendant(of: navigationBar, matching: find.text('Subscriptions'))
      : find.descendant(
          of: navigationRail,
          matching: find.text('Subscriptions'),
        );
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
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
      category: 'Entertainment',
      reminderEnabled: true,
      reminderDaysBefore: 3,
      notes: null,
    ),
  );

  return switch (status) {
    SubscriptionStatus.active => created,
    SubscriptionStatus.paused => repository.pause(created.id),
    SubscriptionStatus.canceled => repository.cancel(created.id),
  };
}
