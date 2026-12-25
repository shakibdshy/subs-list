import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets(
    'creates a Subscription from the empty list, shows it in the list and detail',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ).copyWith(defaultReminderDays: 7),
      );

      await pumpTestApp(tester, app);
      await _openSubscriptions(tester);

      expect(find.byKey(const Key('subscriptions-empty-state')), findsOneWidget);
      expect(find.byKey(const Key('add-subscription-button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('add-subscription-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('add-subscription-screen')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('add-subscription-name')),
        'Netflix',
      );
      await tester.enterText(
        find.byKey(const Key('add-subscription-price')),
        r'$15.99',
      );
      await tester.enterText(
        find.byKey(const Key('add-subscription-category')),
        '  Streaming   Services  ',
      );
      await tester.enterText(
        find.byKey(const Key('add-subscription-notes')),
        'Family plan',
      );

      await tester.tap(find.byKey(const Key('add-subscription-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('add-subscription-save')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
      expect(find.byKey(const Key('subscriptions-empty-state')), findsNothing);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.textContaining(r'$15.99'), findsWidgets);
      expect(find.textContaining('Monthly'), findsWidgets);
      expect(find.textContaining(r'Monthly Equivalent: $15.99'), findsOneWidget);
      expect(find.textContaining('Active'), findsOneWidget);

      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('subscription-detail-screen')), findsOneWidget);
      expect(find.byKey(const Key('subscription-detail-name')), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.textContaining('Streaming Services'), findsOneWidget);
      expect(find.textContaining('Family plan'), findsOneWidget);
      expect(find.textContaining('7 days'), findsOneWidget);
      expect(find.textContaining('Active'), findsOneWidget);
      expect(find.textContaining('Monthly Equivalent'), findsOneWidget);
      expect(find.textContaining('Yearly Equivalent'), findsOneWidget);
      expect(find.text(r'$191.88'), findsOneWidget);
    },
  );

  testWidgets('shows inline errors and writes nothing for an invalid form', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add-subscription-price')),
      '1,234.56',
    );
    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('add-subscription-screen')), findsOneWidget);
    expect(find.text('Name is required.'), findsOneWidget);
    expect(
      find.text('Enter a valid price without thousands separators.'),
      findsOneWidget,
    );
    expect(find.text('Next Renewal Date is required.'), findsOneWidget);
    expect(find.text('1,234.56'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.byKey(const Key('subscriptions-empty-state')), findsOneWidget);
  });

  testWidgets('supports a custom Billing Cycle and Category suggestion', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );

    await pumpTestApp(tester, app);
    await _openSubscriptions(tester);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add-subscription-name')),
      'Gym',
    );
    await tester.enterText(
      find.byKey(const Key('add-subscription-price')),
      '25',
    );
    await tester.tap(find.byKey(const Key('category-suggestion-Entertainment')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-subscription-cycle')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Custom').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('add-subscription-custom-count')),
      '2',
    );
    await tester.tap(find.byKey(const Key('add-subscription-custom-unit')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weeks').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-subscription-date')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('add-subscription-save')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
    expect(find.text('Gym'), findsOneWidget);
    expect(find.textContaining('Every 2 weeks'), findsOneWidget);
    expect(find.textContaining('Entertainment'), findsOneWidget);
  });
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
