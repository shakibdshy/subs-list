import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/app_settings.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

import '../../support/bundled_fonts.dart';
import '../../support/test_app.dart';

void main() {
  // Real font metrics keep layout assertions meaningful.
  setUpAll(loadBundledFonts);

  testWidgets('shows settings defaults and switches theme', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _openSettings(tester, app);

    expect(find.text('USD · United States Dollar'), findsOneWidget);
    expect(find.text('3 days before renewal'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final saved = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.themePreference, ThemePreference.dark);

    final context = tester.element(find.byKey(const Key('settings-screen')));
    expect(Theme.of(context).brightness, Brightness.dark);
  });

  testWidgets('requires a no-conversion confirmation before changing Base Currency', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
      defaultCurrencyCode: 'USD',
    );
    await _openSettings(tester, app);

    await _pickCurrency(tester, optionCode: 'JPY');
    expect(find.text('Change Base Currency?'), findsOneWidget);
    expect(find.textContaining('re-labeled as JPY'), findsOneWidget);
    expect(find.textContaining('No conversion is performed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('base-currency-cancel')));
    await tester.pumpAndSettle();
    expect(find.text('USD · United States Dollar'), findsOneWidget);

    var saved = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.baseCurrencyCode, 'USD');

    await _pickCurrency(tester, optionCode: 'JPY');
    await tester.tap(find.byKey(const Key('base-currency-confirm')));
    await tester.pumpAndSettle();

    expect(find.text('JPY · Japanese Yen'), findsOneWidget);
    saved = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.baseCurrencyCode, 'JPY');
  });

  testWidgets('updates default Reminder Lead Time', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _openSettings(tester, app);

    await tester.tap(
      find.byKey(const Key('settings-reminder-lead-time-dropdown')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reminder-days-12')));
    await tester.pumpAndSettle();

    expect(find.text('12 days before renewal'), findsOneWidget);
    final saved = await app.container
        .read(settingsRepositoryProvider)
        .loadOrCreate(defaultBaseCurrencyCode: 'USD');
    expect(saved.defaultReminderDays, 12);
  });

  testWidgets('describes a zero-day Reminder Lead Time as the renewal day', (
    tester,
  ) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ).copyWith(defaultReminderDays: 0),
    );
    await _openSettings(tester, app);

    expect(find.text('On the renewal day'), findsOneWidget);
  });

  testWidgets('shows privacy and about content', (tester) async {
    setTestViewport(tester, const Size(390, 844));
    final app = await createTestApp(
      settings: AppSettings.defaults(
        baseCurrencyCode: 'USD',
        onboardingComplete: true,
      ),
    );
    await _openSettings(tester, app);

    await tester.scrollUntilVisible(
      find.byKey(const Key('settings-privacy-about')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-privacy-about')));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Privacy & about'),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('not backed up'), findsOneWidget);
    expect(
      find.textContaining('OS app sandbox and device encryption'),
      findsOneWidget,
    );
    expect(
      find.textContaining('no app-level encryption or a biometric/PIN app lock'),
      findsOneWidget,
    );
    expect(
      find.textContaining('reminders appear in-app'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.textContaining('Subs List 0.1.0 (1)'),
      100,
      scrollable: find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.textContaining('Subs List 0.1.0 (1)'), findsOneWidget);
  });
}

Future<void> _openSettings(WidgetTester tester, TestApp app) async {
  await pumpTestApp(tester, app);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Settings'),
    ),
  );
  await tester.pumpAndSettle();
  expect(find.byKey(const Key('settings-screen')), findsOneWidget);
}

Future<void> _pickCurrency(
  WidgetTester tester, {
  required String optionCode,
}) async {
  await tester.tap(find.byKey(const Key('settings-base-currency')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('currency-search-field')),
    optionCode,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('currency-option-$optionCode')));
  await tester.pumpAndSettle();
}
