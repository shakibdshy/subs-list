import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app.dart';

void main() {
  testWidgets('shows Home with bottom navigation on a phone-sized screen', (
    tester,
  ) async {
    _setViewport(tester, const Size(390, 844));
    await _pumpApp(tester);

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
    _setViewport(tester, const Size(390, 844));
    await _pumpApp(tester);

    await _tapPhoneDestination(tester, 'Subscriptions');
    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);

    await _tapPhoneDestination(tester, 'Settings');
    expect(find.byKey(const Key('settings-screen')), findsOneWidget);
  });

  testWidgets('uses a NavigationRail on a wide screen and navigates', (
    tester,
  ) async {
    _setViewport(tester, const Size(1024, 768));
    await _pumpApp(tester);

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

  testWidgets('opens an initial deep-link route', (tester) async {
    _setViewport(tester, const Size(390, 844));
    tester.binding.platformDispatcher.defaultRouteNameTestValue =
        '/subscriptions';
    addTearDown(
      tester.binding.platformDispatcher.clearDefaultRouteNameTestValue,
    );

    await _pumpApp(tester);

    expect(find.byKey(const Key('subscriptions-screen')), findsOneWidget);
  });
}

void _setViewport(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _pumpApp(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: SubsListApp()));
  await tester.pumpAndSettle();
}

Future<void> _tapPhoneDestination(
  WidgetTester tester,
  String label,
) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}
