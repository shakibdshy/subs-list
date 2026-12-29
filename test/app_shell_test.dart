import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';

import 'support/bundled_fonts.dart';
import 'support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets('shows Home with bottom navigation on a phone-sized screen', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    await _pumpOnboardedApp(tester);

    expect(find.byKey(const Key('home-screen')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('sidebar-nav-home')), findsNothing);
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Subscriptions'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('navigates between destinations on a phone-sized screen', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    await _pumpOnboardedApp(tester);

    await _tapPhoneDestination(tester, 'Subscriptions');
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);

    await _tapPhoneDestination(tester, 'Settings');
    expect(find.byKey(const Key('settings-screen')), findsOneWidget);
  });

  testWidgets('shows the desktop sidebar on a wide screen and navigates', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1024, 768));
    await _pumpOnboardedApp(tester);

    expect(find.byKey(const Key('sidebar-nav-home')), findsOneWidget);
    expect(find.byKey(const Key('sidebar-nav-calendar')), findsOneWidget);
    expect(find.byKey(const Key('sidebar-nav-subscriptions')), findsOneWidget);
    expect(find.byKey(const Key('sidebar-nav-settings')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byKey(const Key('sidebar-nav-subscriptions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
  });

  testWidgets('desktop sidebar uses the mockup tinted rail and footer card', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1280, 900));
    await _pumpOnboardedApp(tester);

    // Mockup: `bg-surface-container-low/70` with a `border-r white/50`.
    expect(find.byKey(const Key('desktop-sidebar')), findsOneWidget);
    expect(find.byKey(const Key('sidebar-on-device-card')), findsOneWidget);
    final rail =
        tester
                .widget<DecoratedBox>(find.byKey(const Key('desktop-sidebar')))
                .decoration
            as BoxDecoration;
    expect(
      rail.color,
      CalmPalette.light.surfaceContainerLow.withValues(alpha: 0.70),
    );
    expect(
      (rail.border! as Border).right.color,
      Colors.white.withValues(alpha: 0.50),
    );

    // Mockup: `rounded-lg bg-surface-container-lowest/70 border white/60`.
    final footer =
        tester
                .widget<Container>(
                  find.byKey(const Key('sidebar-on-device-card')),
                )
                .decoration!
            as BoxDecoration;
    expect(
      footer.color,
      CalmPalette.light.surfaceContainerLowest.withValues(alpha: 0.70),
    );
    expect(footer.borderRadius, BorderRadius.circular(16));
    expect(
      (footer.border! as Border).top.color,
      Colors.white.withValues(alpha: 0.60),
    );
    expect(find.text('On-device only'), findsOneWidget);
  });

  testWidgets('falls back to onboarding for non-public deep links', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/subscriptions';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: false,
      ),
    );

    await pumpTestApp(tester, app);

    expect(find.byKey(const Key('onboarding-screen')), findsOneWidget);
    expect(find.byKey(const Key('app-error-screen')), findsNothing);
  });

  testWidgets('opens an initial deep-link route', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/subscriptions';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await _pumpOnboardedApp(tester);

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
  });
}

Future<void> _pumpOnboardedApp(WidgetTester tester) async {
  final app = await createTestApp(
    settings: AppSettings.defaults(
      baseCurrencyCode: 'USD',
      onboardingComplete: true,
    ),
  );
  await pumpTestApp(tester, app);
}

Future<void> _tapPhoneDestination(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}
