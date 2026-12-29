import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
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
  // Real font metrics: the hero relies on pills and prices fitting a line.
  setUpAll(loadBundledFonts);

  // Today is 2026-12-24 and the reminder leads by three days, so a
  // Subscription renewing on Dec 26 is due soon.
  Future<void> pumpDetail(
    WidgetTester tester, {
    required Size viewport,
    int priceMinor = 1549,
  }) async {
    setTestViewport(tester, viewport);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await app.container
        .read(subscriptionRepositoryProvider)
        .create(
          SubscriptionDraft(
            name: 'Netflix Standard',
            priceMinor: priceMinor,
            billingCycle: BillingCycle.monthly,
            nextRenewalDate: DateTime(2026, 12, 26),
            category: 'Entertainment',
            reminderEnabled: true,
            reminderDaysBefore: 3,
            notes: null,
          ),
        );

    await pumpTestApp(tester, app);
    await _openTab(tester, 'Subscriptions');
    await tester.tap(find.text('Netflix Standard'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);
  }

  Finder statusPill() => find.byKey(const Key('subscription-detail-status'));

  /// Right edge of the hero's content, inside the card's 1px rim.
  double heroContentRight(WidgetTester tester, double padding) {
    final card = tester.getRect(
      find
          .ancestor(
            of: find.byKey(const Key('subscription-detail-name')),
            matching: find.byType(GlassCard),
          )
          .first,
    );
    return card.right - padding - 1;
  }

  testWidgets('mobile hero shows the status pill beside Due soon', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));

    expect(statusPill(), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.descendant(of: statusPill(), matching: find.byType(Text)),
          )
          .data,
      'Active',
    );

    // Mockup: the name sits above a row of pills and the category.
    final name = find.byKey(const Key('subscription-detail-name'));
    expect(
      tester.getRect(name).bottom,
      lessThanOrEqualTo(tester.getRect(statusPill()).top),
    );
    final dueSoon = find.byKey(const Key('subscription-detail-due-soon'));
    expect(dueSoon, findsOneWidget);
    expect(
      tester.getRect(statusPill()).center.dy,
      moreOrLessEquals(tester.getRect(dueSoon).center.dy, epsilon: 0.5),
    );
    // The category follows the pills, wrapping like the mockup when narrow.
    final category = find.text('Entertainment');
    expect(category, findsOneWidget);
    expect(
      tester.getRect(category).left,
      greaterThanOrEqualTo(tester.getRect(statusPill()).left),
    );
    expect(
      tester.getRect(category).top,
      greaterThanOrEqualTo(tester.getRect(statusPill()).top),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile price row keeps the yearly equivalent on the line', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));

    final price = tester.getRect(find.text(r'$15.49').first);
    final yearly = tester.getRect(find.text(r'$185.88 / yr'));
    expect(yearly.center.dy, inInclusiveRange(price.top, price.bottom));
    expect(
      yearly.right,
      moreOrLessEquals(heroContentRight(tester, 16), epsilon: 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide header controls share matching rounded corners', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(1280, 900));

    final themeMaterial = tester.widget<Material>(
      find
          .ancestor(
            of: find.byKey(const Key('header-theme-toggle')),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(
      (themeMaterial.shape! as RoundedRectangleBorder).borderRadius,
      BorderRadius.circular(12),
    );
    final edit = find.byKey(const Key('edit-subscription-button'));
    final editContainer = tester.widget<Container>(
      find.descendant(of: edit, matching: find.byType(Container)).first,
    );
    expect(
      (editContainer.decoration! as BoxDecoration).borderRadius,
      BorderRadius.circular(12),
    );
    expect(
      find.descendant(of: edit, matching: find.byIcon(AppIcons.edit)),
      findsOneWidget,
    );
  });

  testWidgets('wide hero shows the pills beside the name', (tester) async {
    await pumpDetail(tester, viewport: const Size(1280, 900));

    final name = find.byKey(const Key('subscription-detail-name'));
    expect(statusPill(), findsOneWidget);
    expect(
      tester.getRect(statusPill()).center.dy,
      moreOrLessEquals(tester.getRect(name).center.dy, epsilon: 0.5),
    );
    expect(find.text('Entertainment · Monthly Billing Cycle'), findsOneWidget);

    // Mockup: the equivalents sit under the price, aligned to the right.
    final price = tester.getRect(find.text(r'$15.49').first);
    final equivalents = tester.getRect(
      find.text(r'$15.49 Monthly Equivalent · $185.88 / yr'),
    );
    expect(equivalents.top, greaterThanOrEqualTo(price.bottom - 0.5));
    expect(
      equivalents.right,
      moreOrLessEquals(heroContentRight(tester, 24), epsilon: 0.5),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('status control sits in a mockup inset track', (tester) async {
    await pumpDetail(tester, viewport: const Size(390, 844));

    final toggle = find.byType(SegmentedToggle<SubscriptionStatus>);
    await _reveal(tester, toggle);

    expect(find.text('Subscription status'), findsOneWidget);
    expect(find.text(_statusDescription), findsNothing);
    final track = tester.widget<Container>(
      find.descendant(of: toggle, matching: find.byType(Container)).first,
    );
    final decoration = track.decoration! as BoxDecoration;
    expect(
      decoration.color,
      CalmPalette.light.surfaceContainerLow.withValues(alpha: 0.75),
    );
    expect(
      (decoration.border! as Border).top.color,
      Colors.white.withValues(alpha: 0.40),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('delete is a tinted full-width pill below the status card', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));

    final delete = find.byKey(const Key('delete-subscription-button'));
    await _reveal(tester, delete);

    expect(tester.widget(delete), isA<FilledButton>());
    final style = tester.widget<FilledButton>(delete).style;
    expect(
      style?.backgroundColor?.resolve({}),
      CalmPalette.light.errorContainer.withValues(alpha: 0.70),
    );
    expect(
      style?.foregroundColor?.resolve({}),
      CalmPalette.light.onErrorContainer,
    );

    final statusCard = tester.getRect(
      find
          .ancestor(
            of: find.byType(SegmentedToggle<SubscriptionStatus>),
            matching: find.byType(GlassCard),
          )
          .first,
    );
    final deleteRect = tester.getRect(delete);
    expect(deleteRect.top, greaterThan(statusCard.bottom));
    expect(deleteRect.width, moreOrLessEquals(statusCard.width, epsilon: 0.5));
    expect(tester.takeException(), isNull);
  });

  // The desktop mockup, unlike the mobile one, explains the status rule and
  // tucks Delete into a tinted card.
  testWidgets('desktop detail keeps the status description and delete card', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(1280, 900));

    final toggle = find.byType(SegmentedToggle<SubscriptionStatus>);
    await _reveal(tester, toggle);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text(_statusDescription), findsOneWidget);

    final delete = find.byKey(const Key('delete-subscription-button'));
    await _reveal(tester, delete);
    expect(
      tester
          .widget<Text>(
            find.descendant(of: delete, matching: find.byType(Text)),
          )
          .data,
      'Delete',
    );
    expect(find.text('Delete Subscription'), findsOneWidget);
    final card = tester.widget<Container>(
      find.ancestor(of: delete, matching: find.byType(Container)).first,
    );
    expect(
      (card.decoration! as BoxDecoration).color,
      CalmPalette.light.errorContainer.withValues(alpha: 0.45),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Billing Cycle card captions the renewal day by layout', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));
    // Mockup: "Monthly" over "Every 27th".
    expect(find.text('Monthly'), findsOneWidget);
    expect(find.text('Every 26th'), findsOneWidget);

    await pumpDetail(tester, viewport: const Size(1280, 900));
    // Mockup: "Renews on the 27th".
    expect(find.text('Renews on the 26th'), findsOneWidget);
  });

  testWidgets('attribute cards follow the mockup tokens', (tester) async {
    await pumpDetail(tester, viewport: const Size(390, 844));

    final card = find
        .ancestor(
          of: find.text('Next Renewal Date'),
          matching: find.byType(GlassCard),
        )
        .first;
    // Mockup: `p-gutter-md rounded-lg`.
    expect(tester.widget<GlassCard>(card).radius, 16);
    expect(tester.widget<GlassCard>(card).padding, const EdgeInsets.all(12));
    // Mockup label: `label-sm`.
    final label = tester.widget<Text>(find.text('Next Renewal Date'));
    expect(label.style?.fontWeight, FontWeight.w500);
    expect(label.style?.letterSpacing, 0.3);
    // Mockup value: "Dec 27, 2026" in `font-title text-title-md`.
    final value = tester.widget<Text>(find.text('Dec 26, 2026'));
    expect(value.style?.fontFamily, isNot('Jost'));
    expect(value.style?.fontSize, 16);
    // Mockup: the countdown is always tertiary, not only when Due Soon.
    final countdown = tester.widget<Text>(find.text('In 2 days'));
    expect(countdown.style?.color, CalmPalette.light.tertiary);
    expect(countdown.style?.fontWeight, FontWeight.w400);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Reminder card reads the lead time and the fire date', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));
    expect(find.textContaining('3 days before'), findsOneWidget);
    expect(find.text('Enabled'), findsOneWidget);
    expect(find.text('Enabled · 3 days before renewal'), findsNothing);

    await pumpDetail(tester, viewport: const Size(1280, 900));
    // The mockup adds the fire date: "Scheduled · Dec 24". Reminders can be
    // on without being scheduled (permission, platform), so the caption
    // states the setting and the day the lead time opens.
    final caption = tester.widget<Text>(
      find.text('Enabled · Due Soon from Dec 23'),
    );
    expect(caption.style?.color, CalmPalette.light.primary);
    expect(tester.takeException(), isNull);
  });

  testWidgets('header title and desktop unit use the title role', (
    tester,
  ) async {
    await pumpDetail(tester, viewport: const Size(390, 844));
    expect(
      tester.widget<Text>(find.text('Subscription')).style?.fontFamily,
      isNot('Jost'),
    );

    await pumpDetail(tester, viewport: const Size(1280, 900));
    // Mockup: the "/ mo" beside the price is `font-body text-title-md`.
    final unit = tester.widget<Text>(find.text('/ mo')).style;
    expect(unit?.fontFamily, 'Instrument Sans');
    expect(unit?.fontSize, 16);
    expect(unit?.fontWeight, FontWeight.w400);
  });

  testWidgets('wide hero keeps the name column when the price is long', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpDetail(
      tester,
      viewport: const Size(768, 900),
      priceMinor: 12345678,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Netflix Standard'), findsOneWidget);
    expect(find.text(r'$123,456.78'), findsOneWidget);
  });
}

const _statusDescription =
    'Paused and Canceled Subscriptions are excluded from totals and upcoming '
    'renewals.';

Future<void> _openTab(WidgetTester tester, String label) async {
  final navigationBar = find.byType(NavigationBar);
  final target = navigationBar.evaluate().isNotEmpty
      ? find.descendant(of: navigationBar, matching: find.text(label))
      : find.byKey(Key('sidebar-nav-${label.toLowerCase()}'));
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
}
