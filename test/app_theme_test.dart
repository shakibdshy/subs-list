import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/theme.dart';

double _contrastRatio(Color foreground, Color background) {
  final lighter = foreground.computeLuminance() > background.computeLuminance()
      ? foreground
      : background;
  final darker = identical(lighter, foreground) ? background : foreground;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void main() {
  test('light and dark color schemes keep readable text contrast', () {
    for (final theme in [SubsListTheme.light, SubsListTheme.dark]) {
      final scheme = theme.colorScheme;
      final pairs = [
        (scheme.onSurface, scheme.surface),
        (scheme.onSurfaceVariant, scheme.surface),
        (scheme.onPrimary, scheme.primary),
        (scheme.onPrimaryContainer, scheme.primaryContainer),
        (scheme.onError, scheme.error),
        (scheme.onSecondaryContainer, scheme.secondaryContainer),
        (scheme.onErrorContainer, scheme.errorContainer),
        (scheme.onTertiaryContainer, scheme.tertiaryContainer),
      ];

      for (final (foreground, background) in pairs) {
        expect(
          _contrastRatio(foreground, background),
          greaterThanOrEqualTo(4.5),
          reason: 'Contrast for $foreground on $background',
        );
      }
    }
  });
}
