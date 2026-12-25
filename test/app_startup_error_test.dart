import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/startup_screens.dart';

void main() {
  testWidgets('shows actionable storage-unavailable guidance', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppLoadErrorScreen(
          error: StateError('Persistent browser storage is unavailable.'),
          onRetry: () {},
        ),
      ),
    );

    expect(find.text('Storage is unavailable'), findsOneWidget);
    expect(find.textContaining('Enable site storage'), findsOneWidget);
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
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('loading screen shows the brand while loading', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: AppLoadingScreen()),
    );

    expect(find.byKey(const Key('app-loading-screen')), findsOneWidget);
    expect(find.text('Subs List'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
