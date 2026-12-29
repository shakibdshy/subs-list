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
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets('edits a Subscription and returns to the updated detail', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    final created = await _seedSubscription(
      app,
      name: 'Netflix',
      nextRenewalDate: DateTime(2026, 12, 31),
      category: 'Entertainment',
      notes: 'Old note',
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    expect(find.byKey(Key('subscription-row-${created.id}')), findsNothing);

    await tester.tap(find.byKey(const Key('edit-subscription-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-subscription-screen')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('add-subscription-cycle')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('add-subscription-cycle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weekly').last);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('add-subscription-name')),
      -200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('add-subscription-name')),
      'Netflix Premium',
    );
    await tester.enterText(
      find.byKey(const Key('add-subscription-price')),
      '19.99',
    );
    await tester.enterText(
      find.byKey(const Key('add-subscription-category')),
      'Streaming',
    );
    await tester.enterText(
      find.byKey(const Key('add-subscription-notes')),
      'New note',
    );

    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);
    expect(find.text('Netflix Premium'), findsOneWidget);
    expect(find.textContaining(r'$19.99'), findsOneWidget);
    expect(find.textContaining('Weekly'), findsWidgets);
    expect(find.textContaining('Streaming'), findsOneWidget);
    expect(find.textContaining('New note'), findsOneWidget);
  });

  testWidgets('pauses, resumes, cancels, and reactivates with a new date', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seedSubscription(
      app,
      name: 'Gym',
      nextRenewalDate: DateTime(2026, 12, 31),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);
    _expectDetailStatus(tester, 'Active');

    await _scrollAndTap(tester, const Key('pause-subscription-button'));
    _expectDetailStatus(tester, 'Paused');
    expect(find.byKey(const Key('resume-subscription-button')), findsOneWidget);

    await _scrollAndTap(tester, const Key('resume-subscription-button'));
    _expectDetailStatus(tester, 'Active');

    await _scrollAndTap(tester, const Key('cancel-subscription-button'));
    expect(find.text('Mark Subscription canceled?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('confirm-cancel-subscription')));
    await tester.pumpAndSettle();
    _expectDetailStatus(tester, 'Canceled');
    expect(find.byKey(const Key('cancel-subscription-button')), findsNothing);
    expect(find.text('—'), findsWidgets);

    await tester.tap(find.byKey(const Key('edit-subscription-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('edit-subscription-screen')), findsOneWidget);
    expect(find.byKey(const Key('add-subscription-date')), findsNothing);

    await tester.tap(find.byKey(const Key('edit-subscription-status')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Active').last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-subscription-date')), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();
    expect(find.text('Next Renewal Date is required.'), findsOneWidget);
    expect(find.byKey(const Key('edit-subscription-screen')), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-subscription-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);
    _expectDetailStatus(tester, 'Active');
  });

  testWidgets('requires confirmation before deleting a Subscription', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seedSubscription(
      app,
      name: 'Gym',
      nextRenewalDate: DateTime(2026, 12, 31),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();

    await _scrollAndTap(tester, const Key('delete-subscription-button'));
    expect(find.text('Delete Subscription?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);

    await tester.tap(find.byKey(const Key('delete-subscription-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-subscription')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.byKey(const Key('subscriptions-empty-state')), findsOneWidget);
  });

  testWidgets('normalizes Next Renewal Date when the app starts', (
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
    await _seedSubscription(
      app,
      name: 'Normalize',
      nextRenewalDate: DateTime(2026, 12, 31),
    );
    clock = DateTime(2027, 2, 10, 12);

    await pumpTestApp(tester, app);
    await tester.pumpAndSettle();
    await _openSubscriptions(tester);
    expect(find.textContaining('Feb 28'), findsOneWidget);
  });

  testWidgets('normalizes Next Renewal Date when the app resumes', (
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
    await _seedSubscription(
      app,
      name: 'Resume',
      nextRenewalDate: DateTime(2026, 12, 31),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    expect(find.textContaining('Dec 31'), findsOneWidget);

    clock = DateTime(2027, 2, 10, 12);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.textContaining('Feb 28'), findsOneWidget);
  });

  testWidgets('failed save keeps form input and shows an error', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seedSubscription(
      app,
      name: 'Gym',
      nextRenewalDate: DateTime(2026, 12, 31),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.text('Gym'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-subscription-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add-subscription-name')),
      'Changed Name',
    );
    await app.database.customStatement(
      "CREATE TRIGGER fail_subscription_update "
      "BEFORE UPDATE ON subscriptions "
      "BEGIN SELECT RAISE(ABORT, 'update failed'); END",
    );

    await tester.tap(find.byKey(const Key('edit-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('edit-subscription-screen')), findsOneWidget);
    expect(find.text('Changed Name'), findsOneWidget);
    expect(
      find.text('Could not save the Subscription. Please try again.'),
      findsOneWidget,
    );
  });
}

/// The detail's status pill and its selected segment both read [label].
void _expectDetailStatus(WidgetTester tester, String label) {
  expect(
    tester
        .widget<Text>(
          find.descendant(
            of: find.byKey(const Key('subscription-detail-status')),
            matching: find.byType(Text),
          ),
        )
        .data,
    label,
  );
  // The segment labelled [label] must be the tinted, selected one.
  final segment = find
      .ancestor(
        of: find.descendant(
          of: find.byType(SegmentedToggle<SubscriptionStatus>),
          matching: find.text(label),
        ),
        matching: find.byType(AnimatedContainer),
      )
      .first;
  final decoration =
      tester.widget<AnimatedContainer>(segment).decoration! as BoxDecoration;
  expect(
    decoration.color,
    CalmPalette.light.secondaryContainer.withValues(alpha: 0.90),
  );
}

Future<Subscription> _seedSubscription(
  TestApp app, {
  required String name,
  required DateTime nextRenewalDate,
  String? category,
  String? notes,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: 1599,
          billingCycle: BillingCycle.monthly,
          nextRenewalDate: nextRenewalDate,
          category: category,
          reminderEnabled: true,
          reminderDaysBefore: 3,
          notes: notes,
        ),
      );
}

Future<void> _openSubscriptions(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Subscriptions'),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollAndTap(WidgetTester tester, Key key) async {
  final finder = find.byKey(key);
  await tester.scrollUntilVisible(
    finder,
    200,
    scrollable: find.byType(Scrollable).last,
  );
  await tester.pumpAndSettle();
  await tester.tap(finder, warnIfMissed: false);
  await tester.pumpAndSettle();
}
