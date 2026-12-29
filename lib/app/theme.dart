import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/tokens.dart';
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
  static const splashLight = seedColor;
  static const splashDark = Color(0xFF0B5F59);
  static const lightSurface = Color(0xFFF7FAF8);
  static const darkSurface = Color(0xFF101414);

  static const displayFont = 'Jost';
  static const bodyFont = 'Instrument Sans';
  static const monoFont = 'Spline Sans Mono';

  static ThemeData get light => _theme(Brightness.light, CalmPalette.light);
  static ThemeData get dark => _theme(Brightness.dark, CalmPalette.dark);

  static ThemeData _theme(Brightness brightness, CalmPalette p) {
    final isLight = brightness == Brightness.light;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.secondary,
      onSecondary: p.onSecondary,
      secondaryContainer: p.secondaryContainer,
      onSecondaryContainer: p.onSecondaryContainer,
      tertiary: p.tertiary,
      onTertiary: p.onTertiary,
      tertiaryContainer: p.tertiaryContainer,
      onTertiaryContainer: p.onTertiaryContainer,
      error: p.error,
      onError: p.onError,
      errorContainer: p.errorContainer,
      onErrorContainer: p.onErrorContainer,
      surface: p.surface,
      onSurface: p.onSurface,
      onSurfaceVariant: p.onSurfaceVariant,
      surfaceDim: isLight ? const Color(0xFFD7DBD9) : p.surface,
      surfaceBright: isLight ? p.surface : const Color(0xFF363A39),
      surfaceContainerLowest: p.surfaceContainerLowest,
      surfaceContainerLow: p.surfaceContainerLow,
      surfaceContainer: p.surfaceContainer,
      surfaceContainerHigh: p.surfaceContainerHigh,
      surfaceContainerHighest: p.surfaceContainerHighest,
      outline: isLight ? const Color(0xFF6E7977) : const Color(0xFF889391),
      outlineVariant: p.outlineVariant,
      inverseSurface: isLight
          ? const Color(0xFF2D3130)
          : const Color(0xFFE0E3E1),
      onInverseSurface: isLight
          ? const Color(0xFFEEF1F0)
          : const Color(0xFF2D3130),
      inversePrimary: isLight
          ? const Color(0xFF80D5CB)
          : const Color(0xFF006A63),
      surfaceTint: Colors.transparent,
      scrim: Colors.black,
      shadow: Colors.black,
    );

    final textTheme = _textTheme(p);
    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: p.inputBorder),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: bodyFont,
      // Desktop/web defaults otherwise compact controls by 8px, which makes
      // Material buttons and fields shorter than the 48dp custom controls
      // beside them (and shrinks their tap targets).
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: p.surface,
      canvasColor: p.surface,
      extensions: [p],
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      iconTheme: IconThemeData(color: p.onSurfaceVariant, size: 20),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: p.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: _style(
          bodyFont,
          18,
          24,
          FontWeight.w600,
          color: p.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: p.cardFill,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.cardBorder),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.inputFill,
        isDense: true,
        labelStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w600,
          color: p.onSurfaceVariant,
          letterSpacing: 0.2,
        ),
        floatingLabelStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w600,
          color: p.primary,
          letterSpacing: 0.2,
        ),
        helperStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w400,
          color: p.onSurfaceVariant,
          letterSpacing: 0.1,
        ),
        hintStyle: _style(
          bodyFont,
          14,
          20,
          FontWeight.w400,
          color: p.onSurfaceVariant.withValues(alpha: 0.75),
        ),
        errorStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w400,
          color: p.error,
          letterSpacing: 0.1,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.primary, width: 1.6),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.error),
        ),
        focusedErrorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: p.error, width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          textStyle: _style(
            bodyFont,
            14,
            20,
            FontWeight.w600,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: _style(
            bodyFont,
            14,
            20,
            FontWeight.w600,
            letterSpacing: 0.1,
          ),
          side: BorderSide(color: p.outlineVariant),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          textStyle: _style(
            bodyFont,
            14,
            20,
            FontWeight.w600,
            letterSpacing: 0.1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.glassLowFill,
        selectedColor: p.secondaryContainer,
        side: BorderSide(color: p.outlineVariant.withValues(alpha: 0.5)),
        shape: const StadiumBorder(),
        labelStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w600,
          color: p.onSurface,
          letterSpacing: 0.2,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: p.cardBorder),
        ),
        titleTextStyle: _style(
          displayFont,
          22,
          28,
          FontWeight.w600,
          color: p.onSurface,
        ),
        contentTextStyle: _style(
          bodyFont,
          14,
          20,
          FontWeight.w400,
          color: p.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: p.surfaceContainerLowest,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: _style(
          bodyFont,
          14,
          20,
          FontWeight.w400,
          color: colorScheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: DividerThemeData(
        color: p.outlineVariant.withValues(alpha: 0.4),
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.onSurfaceVariant,
        textColor: p.onSurface,
        titleTextStyle: _style(
          bodyFont,
          16,
          22,
          FontWeight.w600,
          color: p.onSurface,
        ),
        subtitleTextStyle: _style(
          bodyFont,
          12,
          16,
          FontWeight.w400,
          color: p.onSurfaceVariant,
          letterSpacing: 0.1,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        indicatorColor: p.secondaryContainer.withValues(alpha: 0.85),
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? p.onSecondaryContainer : p.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return _style(
            bodyFont,
            12,
            14,
            FontWeight.w500,
            color: selected ? p.primary : p.onSurfaceVariant,
            letterSpacing: 0.3,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        indicatorColor: p.secondaryContainer.withValues(alpha: 0.85),
        indicatorShape: const StadiumBorder(),
        selectedIconTheme: IconThemeData(
          size: 20,
          color: p.onSecondaryContainer,
        ),
        unselectedIconTheme: IconThemeData(size: 20, color: p.onSurfaceVariant),
        selectedLabelTextStyle: _style(
          bodyFont,
          14,
          20,
          FontWeight.w600,
          color: p.onSecondaryContainer,
          letterSpacing: 0.1,
        ),
        unselectedLabelTextStyle: _style(
          bodyFont,
          14,
          20,
          FontWeight.w600,
          color: p.onSurfaceVariant,
          letterSpacing: 0.1,
        ),
        useIndicator: true,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: p.primary,
        selectionColor: p.secondaryContainer,
        selectionHandleColor: p.primary,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    FontWeight weight, {
    Color? color,
    double letterSpacing = 0,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextTheme _textTheme(CalmPalette p) {
    final display = _style(
      displayFont,
      44,
      50,
      FontWeight.w600,
      color: p.onSurface,
      letterSpacing: -0.5,
    );
    final displayMobile = _style(
      displayFont,
      32,
      38,
      FontWeight.w600,
      color: p.onSurface,
      letterSpacing: -0.25,
    );
    final headlineLarge = _style(
      displayFont,
      28,
      34,
      FontWeight.w600,
      color: p.onSurface,
      letterSpacing: -0.25,
    );
    final headlineMedium = _style(
      displayFont,
      22,
      28,
      FontWeight.w600,
      color: p.onSurface,
    );
    final titleLarge = _style(
      bodyFont,
      18,
      24,
      FontWeight.w600,
      color: p.onSurface,
    );
    final titleMedium = _style(
      bodyFont,
      16,
      22,
      FontWeight.w600,
      color: p.onSurface,
    );
    final bodyLarge = _style(
      bodyFont,
      16,
      24,
      FontWeight.w400,
      color: p.onSurface,
    );
    final bodyMedium = _style(
      bodyFont,
      14,
      20,
      FontWeight.w400,
      color: p.onSurface,
    );
    final bodySmall = _style(
      bodyFont,
      12,
      16,
      FontWeight.w400,
      color: p.onSurfaceVariant,
      letterSpacing: 0.1,
    );
    final labelLarge = _style(
      bodyFont,
      14,
      20,
      FontWeight.w600,
      color: p.onSurface,
      letterSpacing: 0.1,
    );
    final labelMedium = _style(
      bodyFont,
      12,
      16,
      FontWeight.w600,
      color: p.onSurface,
      letterSpacing: 0.2,
    );
    final labelSmall = _style(
      bodyFont,
      12,
      14,
      FontWeight.w500,
      color: p.onSurfaceVariant,
      letterSpacing: 0.3,
    );

    return TextTheme(
      displayLarge: display,
      displayMedium: displayMobile,
      displaySmall: headlineLarge,
      headlineLarge: headlineLarge,
      headlineMedium: headlineMedium,
      // Slot remapping is deliberate: Flutter widgets read headlineSmall and
      // titleSmall for controls, so they point at our title and label sizes
      // rather than adding new sizes. Do not "fix" these to token defaults.
      headlineSmall: titleLarge,
      titleLarge: titleLarge,
      titleMedium: titleMedium,
      titleSmall: labelMedium.copyWith(fontSize: 13),
      bodyLarge: bodyLarge,
      bodyMedium: bodyMedium,
      bodySmall: bodySmall,
      labelLarge: labelLarge,
      labelMedium: labelMedium,
      labelSmall: labelSmall,
    );
  }
}
