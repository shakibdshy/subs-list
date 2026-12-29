import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets('empty Home offers adding a Subscription', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );

    await pumpTestApp(tester, app);

    expect(find.byKey(const Key('home-screen')), findsOneWidget);
    expect(find.byKey(const Key('home-empty-state')), findsOneWidget);

    await tester.tap(find.byKey(const Key('home-add-subscription-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-subscription-screen')), findsOneWidget);
  });

  testWidgets(
    'shows zero totals and points to Subscriptions when only Paused or Canceled exist',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      final paused = await _seed(app, name: 'Paused Gym');
      await app.container.read(subscriptionRepositoryProvider).pause(paused.id);
      final canceled = await _seed(app, name: 'Old Mag');
      await app.container
          .read(subscriptionRepositoryProvider)
          .cancel(canceled.id);

      await pumpTestApp(tester, app);

      expect(find.byKey(const Key('home-no-active-state')), findsOneWidget);
      expect(find.byKey(const Key('home-next-renewal')), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('home-monthly-total')),
          matching: find.text(r'$0.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('home-yearly-total')),
          matching: find.text(r'$0.00'),
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('home-view-subscriptions-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    },
  );

  testWidgets(
    'shows totals, next renewal, upcoming active Subscriptions, and Due Soon badges',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      final streamly = await _seed(
        app,
        name: 'Streamly',
        priceMinor: 1000,
        cycle: BillingCycle.monthly,
        nextRenewalDate: DateTime(2026, 12, 26),
        reminderDaysBefore: 3,
      );
      final cloudBox = await _seed(
        app,
        name: 'Cloud Box',
        priceMinor: 12000,
        cycle: BillingCycle.yearly,
        nextRenewalDate: DateTime(2027, 1, 5),
        reminderDaysBefore: 3,
      );
      final paused = await _seed(
        app,
        name: 'Paused Gym',
        priceMinor: 9999,
        nextRenewalDate: DateTime(2026, 12, 25),
      );
      await app.container.read(subscriptionRepositoryProvider).pause(paused.id);
      final canceled = await _seed(
        app,
        name: 'Old Mag',
        priceMinor: 9999,
        nextRenewalDate: DateTime(2026, 12, 25),
      );
      await app.container
          .read(subscriptionRepositoryProvider)
          .cancel(canceled.id);

      await pumpTestApp(tester, app);

      expect(
        find.descendant(
          of: find.byKey(const Key('home-monthly-total')),
          matching: find.text(r'$20.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('home-yearly-total')),
          matching: find.text(r'$240.00'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const Key('home-next-renewal')),
          matching: find.text('Streamly'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('home-next-renewal-due-soon')),
        findsOneWidget,
      );
      expect(find.byKey(Key('home-upcoming-${streamly.id}')), findsOneWidget);
      expect(find.byKey(Key('home-upcoming-${cloudBox.id}')), findsOneWidget);
      expect(find.text('Paused Gym'), findsNothing);
      expect(find.text('Old Mag'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(Key('home-upcoming-${streamly.id}')),
          matching: find.text('Due Soon'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(Key('home-upcoming-${cloudBox.id}')),
          matching: find.text('Due Soon'),
        ),
        findsNothing,
      );
      // Mockup: the phone chip is a plain pill; only desktop leads with an icon.
      expect(
        find.descendant(
          of: find.byKey(const Key('home-next-renewal-due-soon')),
          matching: find.byType(Icon),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('desktop Next renewal chip leads with the notifications icon', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1280, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Streamly', nextRenewalDate: DateTime(2026, 12, 26));

    await pumpTestApp(tester, app);

    // Mockup chip-with-icon: `gap-1.5 px-3 py-1` with a 16px glyph.
    final chip = find.byKey(const Key('home-next-renewal-due-soon'));
    expect(chip, findsOneWidget);
    expect(
      find.descendant(
        of: chip,
        matching: find.byIcon(AppIcons.notificationsActive),
      ),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: chip,
              matching: find.byIcon(AppIcons.notificationsActive),
            ),
          )
          .size,
      16,
    );
  });

  group('mockup layout', () {
    // Today is 2026-12-24, so a Dec 26 renewal is two days out.
    Future<void> pumpHome(WidgetTester tester, {required Size viewport}) async {
      setTestViewport(tester, viewport);
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      await _seed(
        app,
        name: 'Streamly',
        nextRenewalDate: DateTime(2026, 12, 26),
      );

      await pumpTestApp(tester, app);
    }

    Text textIn(WidgetTester tester, Finder root, String text) {
      return tester.widget<Text>(
        find.descendant(of: root, matching: find.text(text)).first,
      );
    }

    testWidgets('phone shows a compact tappable Next renewal row', (
      tester,
    ) async {
      await pumpHome(tester, viewport: const Size(390, 844));
      final card = find.byKey(const Key('home-next-renewal'));

      // Mockup: avatar, name, "Dec 27, 2026 · In 2 days", and the price.
      expect(find.byKey(const Key('home-next-renewal-view')), findsNothing);
      expect(
        find.descendant(
          of: card,
          matching: find.text('Dec 26, 2026 · In 2 days'),
        ),
        findsOneWidget,
      );
      expect(tester.widget<GlassCard>(card).radius, 24);
      // Mockup price: `font-title text-title-lg`.
      final price = textIn(tester, card, r'$10.00');
      expect(price.style?.fontSize, 18);
      expect(price.style?.fontFamily, isNot('Jost'));

      await tester.tap(
        find.descendant(of: card, matching: find.text('Streamly')),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('subscription-detail-screen')),
        findsOneWidget,
      );
    });

    testWidgets('desktop keeps the detailed card with a headline price', (
      tester,
    ) async {
      await pumpHome(tester, viewport: const Size(1280, 900));
      final card = find.byKey(const Key('home-next-renewal'));

      expect(find.byKey(const Key('home-next-renewal-view')), findsOneWidget);
      // Mockup price: `font-headline text-headline-md`.
      final price = textIn(tester, card, r'$10.00');
      expect(price.style?.fontSize, 22);
      expect(price.style?.fontFamily, 'Jost');
      expect(textIn(tester, card, 'Streamly').style?.fontFamily, isNot('Jost'));
    });

    testWidgets('desktop header actions share the same rounded corners', (
      tester,
    ) async {
      await pumpHome(tester, viewport: const Size(1280, 900));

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
      final addButton = tester.widget<FilledButton>(
        find.descendant(
          of: find.byKey(const Key('home-add-button')),
          matching: find.byType(FilledButton),
        ),
      );
      expect(
        (addButton.style!.shape!.resolve({})! as RoundedRectangleBorder)
            .borderRadius,
        BorderRadius.circular(12),
      );
    });

    testWidgets('phone metrics follow the mockup', (tester) async {
      await pumpHome(tester, viewport: const Size(390, 844));

      expect(
        tester
            .widget<GlassCard>(find.byKey(const Key('home-monthly-total')))
            .radius,
        24,
      );
      expect(_yearlyCard(tester).radius, 16);
      // Mockup: "Remaining Dec", its amount in the primary colour.
      expect(find.text('Remaining Dec'), findsOneWidget);
      final remaining = find.byKey(const Key('home-remaining-total'));
      expect(
        textIn(tester, remaining, r'$10.00').style?.color,
        CalmPalette.light.primary,
      );
      // Section headings are `font-title` (Instrument Sans), not Jost.
      expect(
        tester.widget<Text>(find.text('Next renewal')).style?.fontFamily,
        isNot('Jost'),
      );
      expect(
        tester.widget<Text>(find.text('Upcoming renewals')).style?.fontFamily,
        isNot('Jost'),
      );
      expect(find.text('View all'), findsOneWidget);
    });

    testWidgets('desktop metrics follow the mockup', (tester) async {
      await pumpHome(tester, viewport: const Size(1280, 900));

      expect(_yearlyCard(tester).radius, 24);
      expect(find.text('Remaining in Dec'), findsOneWidget);
      final remaining = find.byKey(const Key('home-remaining-total'));
      expect(
        textIn(tester, remaining, r'$10.00').style?.color,
        CalmPalette.light.onSurface,
      );
      expect(find.text('View all (1)'), findsOneWidget);
    });

    testWidgets('desktop Next renewal holds a long price at large text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      setTestViewport(tester, const Size(1024, 900));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ),
      );
      await _seed(
        app,
        name: 'Big Plan',
        priceMinor: 123456,
        nextRenewalDate: DateTime(2026, 12, 26),
      );

      await pumpTestApp(tester, app);

      // The price may ellipsize, but the rows must not overflow.
      expect(tester.takeException(), isNull);
      expect(find.text(r'$1,234.56'), findsWidgets);
    });
  });

  testWidgets('limits upcoming Subscriptions on Home to five', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final seeded = <Subscription>[];
    for (var day = 25; day <= 30; day++) {
      seeded.add(
        await _seed(
          app,
          name: 'Sub ${day - 24}',
          nextRenewalDate: DateTime(2026, 12, day),
        ),
      );
    }

    await pumpTestApp(tester, app);

    for (final subscription in seeded.take(5)) {
      expect(
        find.byKey(Key('home-upcoming-${subscription.id}')),
        findsOneWidget,
      );
    }
    expect(find.byKey(Key('home-upcoming-${seeded.last.id}')), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(const Key('home-next-renewal')),
        matching: find.text('Sub 1'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('refreshes Due Soon when the app resumes into the lead window', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    var clock = DateTime(2026, 12, 24, 12);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      now: () => clock,
    );
    await _seed(
      app,
      name: 'Soon',
      nextRenewalDate: DateTime(2026, 12, 30),
      reminderDaysBefore: 3,
    );

    await pumpTestApp(tester, app);
    expect(find.byKey(const Key('home-next-renewal-due-soon')), findsNothing);

    clock = DateTime(2026, 12, 27, 12);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-next-renewal-due-soon')), findsOneWidget);
  });
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  int priceMinor = 1000,
  BillingCycle cycle = BillingCycle.monthly,
  DateTime? nextRenewalDate,
  int reminderDaysBefore = 3,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: priceMinor,
          billingCycle: cycle,
          nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 31),
          category: null,
          reminderEnabled: true,
          reminderDaysBefore: reminderDaysBefore,
          notes: null,
        ),
      );
}

/// The glass card inside the Yearly Total metric.
GlassCard _yearlyCard(WidgetTester tester) {
  return tester.widget<GlassCard>(
    find.descendant(
      of: find.byKey(const Key('home-yearly-total')),
      matching: find.byType(GlassCard),
    ),
  );
}
