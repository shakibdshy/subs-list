import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/router.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets('Settings opens the privacy policy and shows required disclosures', (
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
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-privacy-policy')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-privacy-policy')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('privacy-policy-screen')), findsOneWidget);
    expect(find.text('Subs List Privacy Policy'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.textContaining('no analytics'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('no analytics'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('No backup or export'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('No backup or export'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('app-level encryption'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('app-level encryption'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('biometric or PIN'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('biometric or PIN'), findsOneWidget);
  });

  testWidgets('public /privacy is reachable before onboarding', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    tester.binding.platformDispatcher.defaultRouteNameTestValue = '/privacy';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );
    final app = await createTestApp(
      settings: AppSettings.defaults(baseCurrencyCode: 'USD'),
    );

    await pumpTestApp(tester, app);

    expect(find.byKey(const Key('privacy-policy-screen')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('privacy-back-to-app')),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('privacy-back-to-app')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('onboarding-screen')), findsOneWidget);
  });

  testWidgets('deep linking to /privacy renders the policy with a route home', (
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
    app.container.read(appRouterProvider).go('/privacy');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('privacy-policy-screen')), findsOneWidget);
    expect(find.byKey(const Key('privacy-open-app-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('privacy-open-app-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home-screen')), findsOneWidget);
  });

  testWidgets('privacy page passes accessibility guidelines at large text', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );

    await pumpTestApp(tester, app);
    app.container.read(appRouterProvider).go('/privacy');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('privacy-policy-screen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
