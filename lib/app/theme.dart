import 'package:material_ui/material_ui.dart';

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
