import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('shows Home with bottom navigation on a phone-sized screen', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    await _pumpOnboardedApp(tester);

    expect(find.byKey(const Key('home-screen')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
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

  testWidgets('uses a NavigationRail on a wide screen and navigates', (
    tester,
  ) async {
    setTestViewport(tester, const Size(1024, 768));
    await _pumpOnboardedApp(tester);

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.text('Subscriptions'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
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
