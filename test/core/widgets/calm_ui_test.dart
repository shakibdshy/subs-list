import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/app/theme.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';

const _background = Color(0xFFFFE5DB);
const _foreground = Color(0xFF552007);

void main() {
  testWidgets('hero glass uses a flat fill behind its rim', (tester) async {
    await _pumpHost(
      tester,
      const GlassCard(
        style: GlassStyle.hero,
        child: SizedBox(width: 200, height: 100),
      ),
    );

    // Mockup: `bg-primary/90` with a 1px rim and no gradient across the top.
    final paint = _paintOf(tester, find.byType(GlassCard));
    expect(paint.gradient, isNull);
    expect(paint.color, CalmPalette.light.heroFill);
    expect((paint.border! as Border).top.color, CalmPalette.light.heroBorder);
  });

  testWidgets('regular glass keeps the card rim with no gradient', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const GlassCard(child: SizedBox(width: 200, height: 100)),
    );

    final paint = _paintOf(tester, find.byType(GlassCard));
    expect(paint.gradient, isNull);
    expect(paint.color, CalmPalette.light.cardFill);
    expect((paint.border! as Border).top.color, CalmPalette.light.cardBorder);
  });

  testWidgets('pills use the label-sm token and can lead with an icon', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const CalmPill(
        label: 'Due Soon',
        background: _background,
        foreground: _foreground,
      ),
    );

    // Mockup: `px-2 py-0.5 ... font-label text-label-sm`.
    var padding = _pillPadding(tester);
    expect(padding.horizontal, 16);
    expect(padding.vertical, 4);
    final label = tester.widget<Text>(
      find.descendant(of: find.byType(CalmPill), matching: find.byType(Text)),
    );
    expect(label.style?.fontWeight, FontWeight.w500);
    expect(label.style?.height, 14 / 12);
    expect(label.style?.letterSpacing, 0.3);

    // Mockup chip-with-icon: `gap-1.5 px-3 py-1` with a 16px glyph.
    await _pumpHost(
      tester,
      const CalmPill(
        label: 'Due Soon',
        icon: AppIcons.notificationsActive,
        background: _background,
        foreground: _foreground,
      ),
    );
    final glyph = find.descendant(
      of: find.byType(CalmPill),
      matching: find.byIcon(AppIcons.notificationsActive),
    );
    expect(glyph, findsOneWidget);
    expect(tester.widget<Icon>(glyph).size, 16);
    padding = _pillPadding(tester);
    expect(padding.horizontal, 24);
  });

  testWidgets('a pill squeezed into a narrow slot ellipsizes, not overflows', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      const Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 72,
          child: CalmPill(
            label: 'Due Soon',
            icon: AppIcons.notificationsActive,
            background: _background,
            foreground: _foreground,
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final label = tester.widget<Text>(
      find.descendant(of: find.byType(CalmPill), matching: find.byType(Text)),
    );
    expect(label.overflow, TextOverflow.ellipsis);
  });

  testWidgets('a segmented toggle insets its pill evenly on every side', (
    tester,
  ) async {
    await _pumpHost(
      tester,
      SegmentedToggle<String>(
        selected: 'a',
        onChanged: (_) {},
        options: const [
          SegmentOption(value: 'a', label: 'Light'),
          SegmentOption(value: 'b', label: 'Dark'),
        ],
      ),
    );

    final track = find
        .descendant(
          of: find.byType(SegmentedToggle<String>),
          matching: find.byType(Container),
        )
        .first;
    final segments = find.descendant(
      of: find.byType(SegmentedToggle<String>),
      matching: find.byType(AnimatedContainer),
    );
    final trackRect = tester.getRect(track);
    final firstRect = tester.getRect(segments.at(0));
    final lastRect = tester.getRect(segments.at(1));
    final firstPill = firstRect.deflate(4);
    final lastPill = lastRect.deflate(4);
    expect(firstRect.height, 48);
    expect(lastRect.height, 48);
    expect(firstPill.height, 40);
    // The border sits outside the option row, so the tinted pills keep the
    // same gap to every edge of the track once their 4px margins are removed.
    expect(
      firstPill.left - trackRect.left,
      moreOrLessEquals(firstPill.top - trackRect.top, epsilon: 0.01),
    );
    expect(
      trackRect.bottom - firstPill.bottom,
      moreOrLessEquals(firstPill.top - trackRect.top, epsilon: 0.01),
    );
    expect(
      trackRect.right - lastPill.right,
      moreOrLessEquals(lastPill.top - trackRect.top, epsilon: 0.01),
    );
    expect(
      trackRect.bottom - lastPill.bottom,
      moreOrLessEquals(lastPill.top - trackRect.top, epsilon: 0.01),
    );
  });

  testWidgets('an expanded primary button fills the width it is given', (
    tester,
  ) async {
    // Mockup: the form footer's `w-full` save button.
    await _pumpHost(
      tester,
      const SizedBox(
        width: 300,
        child: CalmPrimaryButton(
          label: 'Save subscription',
          expand: true,
          onPressed: null,
        ),
      ),
    );

    final button = tester.getRect(find.byType(FilledButton));
    expect(button.width, 300);
  });
}

BoxDecoration _paintOf(WidgetTester tester, Finder root) {
  final container = tester.widget<Container>(
    find.descendant(of: root, matching: find.byType(Container)).first,
  );
  return container.decoration! as BoxDecoration;
}

EdgeInsets _pillPadding(WidgetTester tester) {
  final pill = tester.widget<Container>(
    find
        .descendant(of: find.byType(CalmPill), matching: find.byType(Container))
        .first,
  );
  return pill.padding! as EdgeInsets;
}

Future<void> _pumpHost(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: SubsListTheme.light,
      home: Scaffold(body: Center(child: child)),
    ),
  );
}
