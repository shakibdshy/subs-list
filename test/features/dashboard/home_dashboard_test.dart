import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/test_app.dart';

void main() {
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
      await app.container
          .read(subscriptionRepositoryProvider)
          .pause(paused.id);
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

      await tester.tap(
        find.byKey(const Key('home-view-subscriptions-button')),
      );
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
      await app.container
          .read(subscriptionRepositoryProvider)
          .pause(paused.id);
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
      expect(
        find.byKey(Key('home-upcoming-${streamly.id}')),
        findsOneWidget,
      );
      expect(
        find.byKey(Key('home-upcoming-${cloudBox.id}')),
        findsOneWidget,
      );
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
    },
  );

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
    expect(
      find.byKey(Key('home-upcoming-${seeded.last.id}')),
      findsNothing,
    );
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

    expect(
      find.byKey(const Key('home-next-renewal-due-soon')),
      findsOneWidget,
    );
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
