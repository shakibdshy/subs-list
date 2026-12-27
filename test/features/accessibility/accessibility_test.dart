import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics: the box-glyph test font both hides and fabricates
  // overflows, so the guidelines below only mean something with the same
  // fonts the app ships.
  setUpAll(loadBundledFonts);

  testWidgets('the Calendar meets tap target guidelines', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final semantics = tester.ensureSemantics();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(
      app,
      name: 'Netflix',
      category: 'Entertainment',
      nextRenewalDate: DateTime(2026, 12, 26),
    );

    await pumpTestApp(tester, app);
    await _openTab(tester, 'Calendar');
    // Every day cell, month-nav circle, and mode segment.
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('desktop band widths avoid overflow on Calendar and Home', (
    tester,
  ) async {
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(
      app,
      name: 'Adobe Creative Cloud',
      category: 'Productivity',
      priceMinor: 5999,
      nextRenewalDate: DateTime(2026, 12, 26),
    );

    for (final width in [768.0, 900.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        setTestViewport(tester, Size(width, 900));
        await pumpTestApp(tester, app);

        expect(
          tester.takeException(),
          isNull,
          reason: 'Home at $width @ $scale',
        );
        await _openTab(tester, 'Calendar');
        expect(
          tester.takeException(),
          isNull,
          reason: 'Calendar at $width @ $scale',
        );
        await _scrollToEnd(tester);
        expect(
          tester.takeException(),
          isNull,
          reason: 'Calendar end at $width @ $scale',
        );
        await _openTab(tester, 'Home');
      }
    }
  });

  testWidgets('key screens meet tap target and labeling guidelines', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final semantics = tester.ensureSemantics();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');

    await pumpTestApp(tester, app);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await _openTab(tester, 'Subscriptions');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openTab(tester, 'Settings');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await _openTab(tester, 'Subscriptions');
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    semantics.dispose();
  });

  testWidgets('wide layout and dark theme meet accessibility guidelines', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1280, 900));
    final semantics = tester.ensureSemantics();
    tester.platformDispatcher.textScaleFactorTestValue = 0.9;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ).copyWith(themePreference: ThemePreference.dark),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');

    await pumpTestApp(tester, app);
    expect(find.byType(NavigationRail), findsOneWidget);
    final context = tester.element(find.byKey(const Key('home-screen')));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await _openTab(tester, 'Subscriptions');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await _openTab(tester, 'Settings');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    semantics.dispose();
  });

  testWidgets('key screens avoid overflow at large text sizes', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');

    await pumpTestApp(tester, app);
    expect(tester.takeException(), isNull);

    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);

    await _openTab(tester, 'Subscriptions');
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);

    await _openTab(tester, 'Settings');
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);

    await _openTab(tester, 'Subscriptions');
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('onboarding avoids overflow at large text sizes', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await createTestApp(
      settings: AppSettings.defaults(baseCurrencyCode: 'USD'),
    );

    await pumpTestApp(tester, app);

    expect(find.byKey(const Key('onboarding-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('onboarding-get-started')), findsOneWidget);
  });

  testWidgets('compact phone width avoids overflow on key screens', (
    tester,
  ) async {
    setTestViewport(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');
    // A six-figure price stresses the phone Next-renewal and list rows at
    // this width and scale.
    await _seed(app, name: 'Adobe Creative Cloud', priceMinor: 129900);

    await pumpTestApp(tester, app);
    expect(tester.takeException(), isNull);
    await _openTab(tester, 'Subscriptions');
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('add-subscription-button')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _openTab(tester, 'Settings');
    expect(tester.takeException(), isNull);
    await _scrollToEnd(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('key controls expose meaningful semantic labels', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final semantics = tester.ensureSemantics();
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _seed(app, name: 'Netflix', category: 'Entertainment');

    await pumpTestApp(tester, app);
    expect(find.bySemanticsLabel(RegExp('Home')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Subscriptions')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Settings')), findsWidgets);

    await _openTab(tester, 'Subscriptions');
    expect(
      find.bySemanticsLabel(RegExp('Search Subscriptions')),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel(RegExp('Status filter')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Category filter')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Sort filter')), findsOneWidget);

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Edit Subscription'), findsOneWidget);
    expect(
      tester
          .getSemantics(find.byTooltip('Edit Subscription'))
          .getSemanticsData()
          .tooltip,
      'Edit Subscription',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await _openTab(tester, 'Settings');
    await _scrollToKey(tester, const Key('settings-privacy-about'));
    expect(find.bySemanticsLabel(RegExp('Privacy & about')), findsOneWidget);

    await _openTab(tester, 'Home');
    await tester.tap(find.byKey(const Key('home-view-all-subscriptions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);

    semantics.dispose();
  });
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  String? category,
  int priceMinor = 1599,
  DateTime? nextRenewalDate,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: priceMinor,
          billingCycle: BillingCycle.monthly,
          nextRenewalDate: nextRenewalDate ?? DateTime(2026, 12, 26),
          category: category,
          reminderEnabled: true,
          reminderDaysBefore: 3,
          notes: null,
        ),
      );
}

Future<void> _openTab(WidgetTester tester, String label) async {
  final navigationBar = find.byType(NavigationBar);
  final navigationRail = find.byType(NavigationRail);
  final target = navigationBar.evaluate().isNotEmpty
      ? find.descendant(of: navigationBar, matching: find.text(label))
      : find.descendant(of: navigationRail, matching: find.text(label));
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _scrollToKey(WidgetTester tester, Key key) async {
  await tester.scrollUntilVisible(
    find.byKey(key),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

Future<void> _scrollToEnd(WidgetTester tester) async {
  final scrollable = find.byType(Scrollable).first;
  for (var i = 0; i < 8; i++) {
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
}
