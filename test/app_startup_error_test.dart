import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/startup_screens.dart';
import 'package:subs_list/core/errors/app_errors.dart';
import 'package:subs_list/core/widgets/load_error_view.dart';

import 'support/test_app.dart';

void main() {
  testWidgets('shows actionable storage-unavailable guidance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppLoadErrorScreen(
          error: const StorageUnavailableException(),
          onRetry: () {},
        ),
      ),
    );

    expect(find.text('Storage is unavailable'), findsOneWidget);
    expect(find.textContaining('Enable site storage'), findsOneWidget);
    expect(
      find.textContaining('Storage error: browser storage unavailable.'),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('shows consistent recovery guidance for other startup errors', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppLoadErrorScreen(
          error: StateError('database corrupted'),
          onRetry: () {},
        ),
      ),
    );

    expect(find.text("Subs List couldn't load your data."), findsOneWidget);
    expect(find.textContaining('data has not been changed'), findsOneWidget);
    expect(find.textContaining('Startup error (StateError)'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('recovery views scroll cleanly in landscape at large text', (
    tester,
  ) async {
    setTestViewport(tester, const Size(640, 320));
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      MaterialApp(
        home: AppLoadErrorScreen(
          error: StateError('database corrupted'),
          onRetry: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(child: LoadErrorView(onRetry: () {})),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading screen shows the brand while loading', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AppLoadingScreen()));

    expect(find.byKey(const Key('app-loading-screen')), findsOneWidget);
    expect(find.text('Subs List'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
