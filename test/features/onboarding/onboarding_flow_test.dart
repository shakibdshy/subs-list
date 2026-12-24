import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

import '../../support/test_app.dart';

void main() {
  testWidgets(
    'first launch shows onboarding with locale currency and local-only disclosure',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(defaultCurrencyCode: 'EUR');

      await pumpTestApp(tester, app);

      expect(find.byKey(const Key('onboarding-screen')), findsOneWidget);
      expect(find.text('Welcome to Subs List'), findsOneWidget);
      expect(find.text('EUR · Euro'), findsOneWidget);
      expect(find.textContaining('not backed up'), findsOneWidget);
      expect(find.textContaining('Uninstalling'), findsOneWidget);
    },
  );

  testWidgets(
    'completes onboarding with the selected Base Currency and enters the app',
    (tester) async {
      setTestViewport(tester, const Size(390, 844));
      final app = await createTestApp(defaultCurrencyCode: 'EUR');

      await pumpTestApp(tester, app);
      await tester.tap(find.byKey(const Key('onboarding-currency-selector')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const Key('currency-search-field')),
        'JPY',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('currency-option-JPY')));
      await tester.pumpAndSettle();

      expect(find.text('JPY · Japanese Yen'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding-get-started')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-screen')), findsOneWidget);

      final saved = await app.container
          .read(settingsRepositoryProvider)
          .loadOrCreate(defaultBaseCurrencyCode: 'EUR');
      expect(saved.baseCurrencyCode, 'JPY');
      expect(saved.onboardingComplete, isTrue);
    },
  );

  testWidgets('returning users skip onboarding and land on Home', (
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

    expect(find.byKey(const Key('onboarding-screen')), findsNothing);
    expect(find.byKey(const Key('home-screen')), findsOneWidget);
  });
}
