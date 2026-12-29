import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/subscriptions/domain/billing_cycle.dart';
import 'package:subs_list/features/subscriptions/domain/subscription.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets('shows month summary, grid, and selected day interactions', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      today: DateTime(2026, 12, 24, 12),
    );
    final netflix = await _seed(
      app,
      name: 'Netflix Standard',
      priceMinor: 1549,
      cycle: BillingCycle.monthly,
      nextRenewalDate: DateTime(2026, 12, 26),
      category: 'Entertainment',
    );
    final spotify = await _seed(
      app,
      name: 'Spotify Duo',
      priceMinor: 1499,
      cycle: BillingCycle.monthly,
      nextRenewalDate: DateTime(2026, 12, 28),
      category: 'Entertainment',
    );
    await _seed(
      app,
      name: 'Cloud Storage',
      priceMinor: 12000,
      cycle: BillingCycle.yearly,
      nextRenewalDate: DateTime(2027, 1, 5),
      category: 'Productivity',
    );

    await pumpTestApp(tester, app);
    await _openTab(tester, 'Calendar');

    expect(find.byKey(const Key('calendar-screen')), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('calendar-amount'))).data,
      r'$40.48',
    );
    expect(find.byKey(const Key('calendar-day-26')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('calendar-day-title'))).data,
      'Dec 26, 2026',
    );
    expect(find.byKey(Key('calendar-day-item-${netflix.id}')), findsOneWidget);

    await tester.tap(find.byKey(const Key('calendar-mode-remaining')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('calendar-amount'))).data,
      r'$30.48',
    );

    await tester.tap(find.byKey(const Key('calendar-day-28')));
    await tester.pumpAndSettle();
    expect(find.text('Dec 28, 2026'), findsOneWidget);
    expect(find.byKey(Key('calendar-day-item-${spotify.id}')), findsOneWidget);
    expect(find.byKey(Key('calendar-day-item-${netflix.id}')), findsNothing);

    await tester.tap(find.byKey(const Key('calendar-next-month')));
    await tester.pumpAndSettle();
    expect(find.text('January 2027'), findsOneWidget);

    await tester.tap(find.byKey(const Key('calendar-day-5')));
    await tester.pumpAndSettle();
    expect(find.text('Jan 5, 2027'), findsOneWidget);
    expect(find.text('Cloud Storage'), findsOneWidget);

    await tester.tap(find.byKey(const Key('calendar-prev-month')));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide dark calendar shows Day Total without overflow', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1280, 900));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ).copyWith(themePreference: ThemePreference.dark),
      today: DateTime(2026, 12, 24, 12),
    );
    await _seed(
      app,
      name: 'Netflix Standard',
      priceMinor: 1549,
      cycle: BillingCycle.monthly,
      nextRenewalDate: DateTime(2026, 12, 26),
      category: 'Entertainment',
    );

    await pumpTestApp(tester, app);
    await _openTab(tester, 'Calendar');

    expect(find.byKey(const Key('calendar-day-title')), findsOneWidget);
    expect(find.byKey(const Key('calendar-day-subtitle')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('calendar-day-total'))).data,
      r'$15.49',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty calendar offers adding a Subscription', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      today: DateTime(2026, 12, 24, 12),
    );

    await pumpTestApp(tester, app);
    await _openTab(tester, 'Calendar');

    expect(find.byKey(const Key('calendar-empty-state')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('calendar-add-subscription-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add-subscription-screen')), findsOneWidget);
  });

  group('mockup day-cell and navigation styling', () {
    // Mockup: light uses surface-container-low, dark uses surface-container.
    const light = CalmPalette.light;
    const dark = CalmPalette.dark;

    Future<Subscription> pumpCalendar(
      WidgetTester tester, {
      required Size viewport,
      ThemePreference preference = ThemePreference.light,
    }) async {
      setTestViewport(tester, viewport);
      final app = await createTestApp(
        settings: AppSettings.defaults(
          baseCurrencyCode: 'USD',
          onboardingComplete: true,
        ).copyWith(themePreference: preference),
        today: DateTime(2026, 12, 5, 12),
      );
      // Dec 8 is the first upcoming renewal, so it opens selected and
      // Dec 20 stays an ordinary renewal cell.
      final first = await _seed(
        app,
        name: 'Alpha',
        priceMinor: 900,
        cycle: BillingCycle.monthly,
        nextRenewalDate: DateTime(2026, 12, 8),
      );
      await _seed(
        app,
        name: 'Bravo',
        priceMinor: 1500,
        cycle: BillingCycle.monthly,
        nextRenewalDate: DateTime(2026, 12, 20),
      );

      await pumpTestApp(tester, app);
      await _openTab(tester, 'Calendar');
      return first;
    }

    testWidgets('mobile light month navigation and mode toggle match mockup', (
      tester,
    ) async {
      await pumpCalendar(tester, viewport: const Size(390, 844));

      final circle = _navCircleDecoration(tester);
      expect(circle.color, light.surfaceContainerLow.withValues(alpha: 0.80));
      expect((circle.border! as Border).top.color.a, 0);
      expect(_navIcon(tester).color, light.onSurfaceVariant);

      final track = _modeToggleTrackDecoration(tester);
      expect(track.color, light.surfaceContainerLow.withValues(alpha: 0.80));
      expect(
        (track.border! as Border).top.color,
        Colors.white.withValues(alpha: 0.50),
      );
      // Mockup: label-sm segments with 12px side padding on mobile.
      expect(_modeSegmentFontWeight(tester), FontWeight.w500);
      expect(_modeSegmentHorizontalPadding(tester), 24);
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile light day cells use mockup fills without borders', (
      tester,
    ) async {
      await pumpCalendar(tester, viewport: const Size(390, 844));

      expect(
        tester.widget<Text>(find.text('M')).style?.fontWeight,
        FontWeight.w500,
      );

      final renewal = _cellDecoration(tester, 20);
      expect(renewal.color, light.surfaceContainerLow.withValues(alpha: 0.75));
      expect((renewal.border! as Border).top.color.a, 0);

      final plain = _cellDecoration(tester, 15);
      expect(plain.color, light.surfaceContainerLow.withValues(alpha: 0.65));
      expect((plain.border! as Border).top.color.a, 0);

      expect(
        _emptyCellFill(tester),
        light.surfaceContainerLow.withValues(alpha: 0.40),
      );
      expect(_dayNumberWeight(tester, 20), FontWeight.w500);
      expect(_dayNumberWeight(tester, 15), FontWeight.w500);
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide light day cells and rows use the faint white border', (
      tester,
    ) async {
      final first = await pumpCalendar(tester, viewport: const Size(1280, 900));

      expect(
        tester.widget<Text>(find.text('Mon')).style?.fontWeight,
        FontWeight.w600,
      );

      final renewal = _cellDecoration(tester, 20);
      expect(renewal.color, light.surfaceContainerLow.withValues(alpha: 0.75));
      expect(
        (renewal.border! as Border).top.color,
        Colors.white.withValues(alpha: 0.40),
      );

      final plain = _cellDecoration(tester, 15);
      expect(plain.color, light.surfaceContainerLow.withValues(alpha: 0.65));
      expect((plain.border! as Border).top.color.a, 0);

      final row = _inkDecoration(
        tester,
        find.byKey(Key('calendar-day-item-${first.id}')),
      );
      expect(row.color, light.surfaceContainerLow.withValues(alpha: 0.75));
      expect(
        (row.border! as Border).top.color,
        Colors.white.withValues(alpha: 0.40),
      );

      expect(_dayNumberWeight(tester, 20), FontWeight.w600);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dark calendar uses surface-container like the mockup', (
      tester,
    ) async {
      await pumpCalendar(
        tester,
        viewport: const Size(1280, 900),
        preference: ThemePreference.dark,
      );

      final circle = _navCircleDecoration(tester);
      expect(circle.color, dark.surfaceContainer.withValues(alpha: 0.70));
      expect((circle.border! as Border).top.color.a, 0);
      expect(_navIcon(tester).color, dark.onSurfaceVariant);

      final track = _modeToggleTrackDecoration(tester);
      expect(track.color, dark.surfaceContainer.withValues(alpha: 0.70));
      expect(
        (track.border! as Border).top.color,
        Colors.white.withValues(alpha: 0.10),
      );
      // Mockup: label-md segments on desktop.
      expect(_modeSegmentFontWeight(tester), FontWeight.w600);

      final renewal = _cellDecoration(tester, 20);
      expect(renewal.color, dark.surfaceContainer.withValues(alpha: 0.60));
      expect(
        (renewal.border! as Border).top.color,
        Colors.white.withValues(alpha: 0.10),
      );

      final plain = _cellDecoration(tester, 15);
      expect(plain.color, dark.surfaceContainer.withValues(alpha: 0.50));

      expect(
        _emptyCellFill(tester),
        dark.surfaceContainer.withValues(alpha: 0.30),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mode toggle insets the selected pill evenly on every side', (
      tester,
    ) async {
      await pumpCalendar(tester, viewport: const Size(390, 844));

      final track = find
          .ancestor(
            of: find.byKey(const Key('calendar-mode-total')),
            matching: find.byType(Container),
          )
          .first;
      final total = find
          .descendant(
            of: find.byKey(const Key('calendar-mode-total')),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      final remaining = find
          .descendant(
            of: find.byKey(const Key('calendar-mode-remaining')),
            matching: find.byType(AnimatedContainer),
          )
          .first;
      final trackRect = tester.getRect(track);
      final totalRect = tester.getRect(total);
      final remainingRect = tester.getRect(remaining);
      // AnimatedContainer includes its 4px margin; the tinted pill sits
      // inside it, with the track's 1px border outside the option row.
      final totalPill = totalRect.deflate(4);
      final remainingPill = remainingRect.deflate(4);
      expect(totalRect.height, 48);
      expect(remainingRect.height, 48);
      expect(totalPill.height, 40);
      expect(
        totalPill.left - trackRect.left,
        moreOrLessEquals(totalPill.top - trackRect.top, epsilon: 0.01),
      );
      expect(
        trackRect.bottom - totalPill.bottom,
        moreOrLessEquals(totalPill.top - trackRect.top, epsilon: 0.01),
      );
      expect(
        trackRect.right - remainingPill.right,
        moreOrLessEquals(remainingPill.top - trackRect.top, epsilon: 0.01),
      );
      expect(
        trackRect.bottom - remainingPill.bottom,
        moreOrLessEquals(remainingPill.top - trackRect.top, epsilon: 0.01),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('wide day row price ends at the row right padding', (
      tester,
    ) async {
      final first = await pumpCalendar(tester, viewport: const Size(1280, 900));
      final row = find.byKey(Key('calendar-day-item-${first.id}'));
      final price = find.descendant(of: row, matching: find.text(r'$9.00'));
      final rowRect = tester.getRect(row);
      final priceRect = tester.getRect(price);
      // The row Ink uses 12px horizontal padding inside a 1px border, so the
      // trailing price must stop 13px inside the row rather than sharing the
      // remaining width with the title column.
      expect(
        rowRect.right - priceRect.right,
        moreOrLessEquals(13, epsilon: 0.5),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('mobile dark renewal cells stay borderless', (tester) async {
      await pumpCalendar(
        tester,
        viewport: const Size(390, 844),
        preference: ThemePreference.dark,
      );

      final renewal = _cellDecoration(tester, 20);
      expect((renewal.border! as Border).top.color.a, 0);
      expect(tester.takeException(), isNull);
    });
  });
}

BoxDecoration _navCircleDecoration(WidgetTester tester) {
  final circle = tester.widget<Container>(
    find
        .descendant(
          of: find.byKey(const Key('calendar-prev-month')),
          matching: find.byType(Container),
        )
        .first,
  );
  return circle.decoration! as BoxDecoration;
}

Icon _navIcon(WidgetTester tester) {
  return tester.widget<Icon>(
    find.descendant(
      of: find.byKey(const Key('calendar-prev-month')),
      matching: find.byType(Icon),
    ),
  );
}

BoxDecoration _modeToggleTrackDecoration(WidgetTester tester) {
  final track = tester.widget<Container>(
    find
        .ancestor(
          of: find.byKey(const Key('calendar-mode-total')),
          matching: find.byType(Container),
        )
        .first,
  );
  return track.decoration! as BoxDecoration;
}

FontWeight? _modeSegmentFontWeight(WidgetTester tester) {
  final label = tester.widget<Text>(
    find.descendant(
      of: find.byKey(const Key('calendar-mode-total')),
      matching: find.byType(Text),
    ),
  );
  return label.style?.fontWeight;
}

double? _modeSegmentHorizontalPadding(WidgetTester tester) {
  final segment = tester.widget<AnimatedContainer>(
    find.descendant(
      of: find.byKey(const Key('calendar-mode-total')),
      matching: find.byType(AnimatedContainer),
    ),
  );
  return (segment.padding as EdgeInsets?)?.horizontal;
}

BoxDecoration _cellDecoration(WidgetTester tester, int day) {
  return _inkDecoration(tester, find.byKey(Key('calendar-day-$day')));
}

BoxDecoration _inkDecoration(WidgetTester tester, Finder root) {
  final ink = tester.widget<Ink>(
    find.descendant(of: root, matching: find.byType(Ink)).first,
  );
  return ink.decoration! as BoxDecoration;
}

FontWeight? _dayNumberWeight(WidgetTester tester, int day) {
  final text = tester.widget<Text>(
    find.descendant(
      of: find.byKey(Key('calendar-day-$day')),
      matching: find.text('$day'),
    ),
  );
  return text.style?.fontWeight;
}

Color _emptyCellFill(WidgetTester tester) {
  final grid = find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == 'December 2026 calendar',
  );
  final cell = tester.widget<Container>(
    find
        .descendant(
          of: grid,
          matching: find.byWidgetPredicate(
            (widget) => widget is Container && widget.constraints != null,
          ),
        )
        .first,
  );
  return (cell.decoration! as BoxDecoration).color!;
}

Future<Subscription> _seed(
  TestApp app, {
  required String name,
  required int priceMinor,
  required BillingCycle cycle,
  required DateTime nextRenewalDate,
  String? category,
}) {
  return app.container
      .read(subscriptionRepositoryProvider)
      .create(
        SubscriptionDraft(
          name: name,
          priceMinor: priceMinor,
          billingCycle: cycle,
          nextRenewalDate: nextRenewalDate,
          category: category,
          reminderEnabled: true,
          reminderDaysBefore: 3,
          notes: null,
        ),
      );
}

Future<void> _openTab(WidgetTester tester, String label) async {
  final navigationBar = find.byType(NavigationBar);
  final target = navigationBar.evaluate().isNotEmpty
      ? find.descendant(of: navigationBar, matching: find.text(label))
      : find.byKey(Key('sidebar-nav-${label.toLowerCase()}'));
  await tester.tap(target);
  await tester.pumpAndSettle();
}
