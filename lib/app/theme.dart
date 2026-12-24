import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';

extension ThemePreferenceMaterialX on ThemePreference {
  ThemeMode get materialThemeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}

abstract final class SubsListTheme {
  static const seedColor = Color(0xFF0F766E);
  static const lightSurface = Color(0xFFF8FAFC);

  static ThemeData get light => _theme(Brightness.light);
  static ThemeData get dark => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );

    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? lightSurface
          : null,
    );
  }
}
