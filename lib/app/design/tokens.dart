import 'package:material_ui/material_ui.dart';

/// Calm Ledger color tokens for one brightness.
@immutable
class CalmPalette extends ThemeExtension<CalmPalette> {
  const CalmPalette({
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.tertiaryContainer,
    required this.onTertiaryContainer,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.surfaceContainerLowest,
    required this.surfaceContainerLow,
    required this.surfaceContainer,
    required this.surfaceContainerHigh,
    required this.surfaceContainerHighest,
    required this.outlineVariant,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.cardFill,
    required this.cardBorder,
    required this.cardHighlight,
    required this.cardShadow,
    required this.heroFill,
    required this.heroBorder,
    required this.heroHighlight,
    required this.heroShadow,
    required this.glassLowFill,
    required this.glassLowBorder,
    required this.glassDimFill,
    required this.inputFill,
    required this.inputBorder,
    required this.insetSurface,
    required this.backdropPrimary,
    required this.backdropTertiary,
    required this.backdropSecondary,
  });

  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color tertiaryContainer;
  final Color onTertiaryContainer;
  final Color error;
  final Color onError;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color surfaceContainerLowest;
  final Color surfaceContainerLow;
  final Color surfaceContainer;
  final Color surfaceContainerHigh;
  final Color surfaceContainerHighest;
  final Color outlineVariant;
  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color cardFill;
  final Color cardBorder;
  final Color cardHighlight;
  final Color cardShadow;
  final Color heroFill;
  final Color heroBorder;
  final Color heroHighlight;
  final Color heroShadow;
  final Color glassLowFill;
  final Color glassLowBorder;
  final Color glassDimFill;
  final Color inputFill;
  final Color inputBorder;

  /// Opaque base for elements inset in a glass card (`insetFill`):
  /// `surface-container-low` in light, `surface-container` in dark.
  final Color insetSurface;
  final Color backdropPrimary;
  final Color backdropTertiary;
  final Color backdropSecondary;

  static const light = CalmPalette(
    background: Color(0xFFF7FAF8),
    onBackground: Color(0xFF181C1C),
    surface: Color(0xFFF7FAF8),
    onSurface: Color(0xFF181C1C),
    onSurfaceVariant: Color(0xFF3E4947),
    primary: Color(0xFF005C55),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF0F766E),
    onPrimaryContainer: Color(0xFFA3FAEF),
    secondary: Color(0xFF466460),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFC5E6E1),
    onSecondaryContainer: Color(0xFF1E3A36),
    tertiary: Color(0xFF7F4025),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFFE5DB),
    onTertiaryContainer: Color(0xFF552007),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF1F4F3),
    surfaceContainer: Color(0xFFEBEFED),
    surfaceContainerHigh: Color(0xFFE5E9E7),
    surfaceContainerHighest: Color(0xFFE0E3E1),
    outlineVariant: Color(0xFFBDC9C6),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    warningContainer: Color(0xFFFEF3C7),
    onWarningContainer: Color(0xFF78350F),
    success: Color(0xFF0F766E),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFCCFBF1),
    onSuccessContainer: Color(0xFF115E59),
    cardFill: Color(0xB3FFFFFF),
    cardBorder: Color(0x99FFFFFF),
    cardHighlight: Color(0xB3FFFFFF),
    cardShadow: Color(0x0F005C55),
    heroFill: Color(0xE6005C55),
    heroBorder: Color(0x4DFFFFFF),
    heroHighlight: Color(0x59FFFFFF),
    heroShadow: Color(0x380F766E),
    glassLowFill: Color(0xCCFFFFFF),
    glassLowBorder: Color(0x99FFFFFF),
    glassDimFill: Color(0xA6F1F4F3),
    inputFill: Color(0xBFF1F4F3),
    inputBorder: Color(0x80FFFFFF),
    insetSurface: Color(0xFFF1F4F3),
    backdropPrimary: Color(0x260F766E),
    backdropTertiary: Color(0x73FFE5DB),
    backdropSecondary: Color(0x66C5E6E1),
  );

  static const dark = CalmPalette(
    background: Color(0xFF101414),
    onBackground: Color(0xFFE0E3E1),
    surface: Color(0xFF101414),
    onSurface: Color(0xFFE0E3E1),
    onSurfaceVariant: Color(0xFFBDC9C6),
    primary: Color(0xFF80D5CB),
    onPrimary: Color(0xFF003733),
    primaryContainer: Color(0xFF0F766E),
    onPrimaryContainer: Color(0xFFA3FAEF),
    secondary: Color(0xFFACCDC8),
    onSecondary: Color(0xFF173532),
    secondaryContainer: Color(0xFF304E4B),
    onSecondaryContainer: Color(0xFFC8E9E4),
    tertiary: Color(0xFFFFB598),
    onTertiary: Color(0xFF552007),
    tertiaryContainer: Color(0xFF9C573A),
    onTertiaryContainer: Color(0xFFFFE5DB),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surfaceContainerLowest: Color(0xFF0B0F0E),
    surfaceContainerLow: Color(0xFF181C1C),
    surfaceContainer: Color(0xFF1C2020),
    surfaceContainerHigh: Color(0xFF262B2A),
    surfaceContainerHighest: Color(0xFF313635),
    outlineVariant: Color(0xFF3E4947),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    warningContainer: Color(0xFF78350F),
    onWarningContainer: Color(0xFFFEF3C7),
    success: Color(0xFF5EEAD4),
    onSuccess: Color(0xFF003733),
    successContainer: Color(0xFF115E59),
    onSuccessContainer: Color(0xFFCCFBF1),
    cardFill: Color(0xA6181C1C),
    cardBorder: Color(0x26FFFFFF),
    cardHighlight: Color(0x1FFFFFFF),
    cardShadow: Color(0x73000000),
    heroFill: Color(0xD90F766E),
    heroBorder: Color(0x33FFFFFF),
    heroHighlight: Color(0x40FFFFFF),
    heroShadow: Color(0x73000000),
    glassLowFill: Color(0xA6181C1C),
    glassLowBorder: Color(0x1AFFFFFF),
    glassDimFill: Color(0x8C181C1C),
    inputFill: Color(0x991C2020),
    inputBorder: Color(0x1AFFFFFF),
    insetSurface: Color(0xFF1C2020),
    backdropPrimary: Color(0x4D0F766E),
    backdropTertiary: Color(0x339C573A),
    backdropSecondary: Color(0x40304E4B),
  );

  static CalmPalette of(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return brightness == Brightness.dark ? dark : light;
  }

  @override
  CalmPalette copyWith({
    Color? background,
    Color? onBackground,
    Color? surface,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? onTertiary,
    Color? tertiaryContainer,
    Color? onTertiaryContainer,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? surfaceContainerLowest,
    Color? surfaceContainerLow,
    Color? surfaceContainer,
    Color? surfaceContainerHigh,
    Color? surfaceContainerHighest,
    Color? outlineVariant,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? cardFill,
    Color? cardBorder,
    Color? cardHighlight,
    Color? cardShadow,
    Color? heroFill,
    Color? heroBorder,
    Color? heroHighlight,
    Color? heroShadow,
    Color? glassLowFill,
    Color? glassLowBorder,
    Color? glassDimFill,
    Color? inputFill,
    Color? inputBorder,
    Color? insetSurface,
    Color? backdropPrimary,
    Color? backdropTertiary,
    Color? backdropSecondary,
  }) {
    return CalmPalette(
      background: background ?? this.background,
      onBackground: onBackground ?? this.onBackground,
      surface: surface ?? this.surface,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      tertiary: tertiary ?? this.tertiary,
      onTertiary: onTertiary ?? this.onTertiary,
      tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
      onTertiaryContainer: onTertiaryContainer ?? this.onTertiaryContainer,
      error: error ?? this.error,
      onError: onError ?? this.onError,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      surfaceContainerLowest:
          surfaceContainerLowest ?? this.surfaceContainerLowest,
      surfaceContainerLow: surfaceContainerLow ?? this.surfaceContainerLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceContainerHigh: surfaceContainerHigh ?? this.surfaceContainerHigh,
      surfaceContainerHighest:
          surfaceContainerHighest ?? this.surfaceContainerHighest,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      cardFill: cardFill ?? this.cardFill,
      cardBorder: cardBorder ?? this.cardBorder,
      cardHighlight: cardHighlight ?? this.cardHighlight,
      cardShadow: cardShadow ?? this.cardShadow,
      heroFill: heroFill ?? this.heroFill,
      heroBorder: heroBorder ?? this.heroBorder,
      heroHighlight: heroHighlight ?? this.heroHighlight,
      heroShadow: heroShadow ?? this.heroShadow,
      glassLowFill: glassLowFill ?? this.glassLowFill,
      glassLowBorder: glassLowBorder ?? this.glassLowBorder,
      glassDimFill: glassDimFill ?? this.glassDimFill,
      inputFill: inputFill ?? this.inputFill,
      inputBorder: inputBorder ?? this.inputBorder,
      insetSurface: insetSurface ?? this.insetSurface,
      backdropPrimary: backdropPrimary ?? this.backdropPrimary,
      backdropTertiary: backdropTertiary ?? this.backdropTertiary,
      backdropSecondary: backdropSecondary ?? this.backdropSecondary,
    );
  }

  @override
  CalmPalette lerp(ThemeExtension<CalmPalette>? other, double t) {
    if (other is! CalmPalette) return this;
    Color blend(Color a, Color b) => Color.lerp(a, b, t)!;
    return CalmPalette(
      background: blend(background, other.background),
      onBackground: blend(onBackground, other.onBackground),
      surface: blend(surface, other.surface),
      onSurface: blend(onSurface, other.onSurface),
      onSurfaceVariant: blend(onSurfaceVariant, other.onSurfaceVariant),
      primary: blend(primary, other.primary),
      onPrimary: blend(onPrimary, other.onPrimary),
      primaryContainer: blend(primaryContainer, other.primaryContainer),
      onPrimaryContainer: blend(onPrimaryContainer, other.onPrimaryContainer),
      secondary: blend(secondary, other.secondary),
      onSecondary: blend(onSecondary, other.onSecondary),
      secondaryContainer: blend(secondaryContainer, other.secondaryContainer),
      onSecondaryContainer: blend(
        onSecondaryContainer,
        other.onSecondaryContainer,
      ),
      tertiary: blend(tertiary, other.tertiary),
      onTertiary: blend(onTertiary, other.onTertiary),
      tertiaryContainer: blend(tertiaryContainer, other.tertiaryContainer),
      onTertiaryContainer: blend(
        onTertiaryContainer,
        other.onTertiaryContainer,
      ),
      error: blend(error, other.error),
      onError: blend(onError, other.onError),
      errorContainer: blend(errorContainer, other.errorContainer),
      onErrorContainer: blend(onErrorContainer, other.onErrorContainer),
      surfaceContainerLowest: blend(
        surfaceContainerLowest,
        other.surfaceContainerLowest,
      ),
      surfaceContainerLow: blend(
        surfaceContainerLow,
        other.surfaceContainerLow,
      ),
      surfaceContainer: blend(surfaceContainer, other.surfaceContainer),
      surfaceContainerHigh: blend(
        surfaceContainerHigh,
        other.surfaceContainerHigh,
      ),
      surfaceContainerHighest: blend(
        surfaceContainerHighest,
        other.surfaceContainerHighest,
      ),
      outlineVariant: blend(outlineVariant, other.outlineVariant),
      warning: blend(warning, other.warning),
      onWarning: blend(onWarning, other.onWarning),
      warningContainer: blend(warningContainer, other.warningContainer),
      onWarningContainer: blend(onWarningContainer, other.onWarningContainer),
      success: blend(success, other.success),
      onSuccess: blend(onSuccess, other.onSuccess),
      successContainer: blend(successContainer, other.successContainer),
      onSuccessContainer: blend(onSuccessContainer, other.onSuccessContainer),
      cardFill: blend(cardFill, other.cardFill),
      cardBorder: blend(cardBorder, other.cardBorder),
      cardHighlight: blend(cardHighlight, other.cardHighlight),
      cardShadow: blend(cardShadow, other.cardShadow),
      heroFill: blend(heroFill, other.heroFill),
      heroBorder: blend(heroBorder, other.heroBorder),
      heroHighlight: blend(heroHighlight, other.heroHighlight),
      heroShadow: blend(heroShadow, other.heroShadow),
      glassLowFill: blend(glassLowFill, other.glassLowFill),
      glassLowBorder: blend(glassLowBorder, other.glassLowBorder),
      glassDimFill: blend(glassDimFill, other.glassDimFill),
      inputFill: blend(inputFill, other.inputFill),
      inputBorder: blend(inputBorder, other.inputBorder),
      insetSurface: blend(insetSurface, other.insetSurface),
      backdropPrimary: blend(backdropPrimary, other.backdropPrimary),
      backdropTertiary: blend(backdropTertiary, other.backdropTertiary),
      backdropSecondary: blend(backdropSecondary, other.backdropSecondary),
    );
  }
}

extension CalmContextX on BuildContext {
  CalmPalette get calm => CalmPalette.of(this);

  /// The mockups' inset fill inside a glass card, for example
  /// `bg-light-surface-container-low/65` in light and
  /// `dark:bg-dark-surface-container/50` in dark.
  Color insetFill({required double light, required double dark}) {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return calm.insetSurface.withValues(alpha: isDark ? dark : light);
  }

  /// The mockups' `border-white/<light> dark:border-white/<dark>` rim.
  Color whiteRim({required double light, required double dark}) {
    final isDark = Theme.of(this).brightness == Brightness.dark;
    return Colors.white.withValues(alpha: isDark ? dark : light);
  }
}

/// Text style helpers that are not part of Material's [TextTheme] slots.
abstract final class CalmText {
  static const _monoFamily = 'Spline Sans Mono';

  static const List<FontFeature> _tabular = [FontFeature.tabularFigures()];

  static TextStyle mono(
    BuildContext context, {
    Color? color,
    double fontSize = 12,
    double height = 16,
  }) {
    return TextStyle(
      fontFamily: _monoFamily,
      fontSize: fontSize,
      fontWeight: FontWeight.w500,
      height: height / fontSize,
      letterSpacing: 0,
      color: color ?? CalmPalette.of(context).onSurface,
      fontFeatures: _tabular,
    );
  }

  static TextStyle tabular(TextStyle? style) {
    return (style ?? const TextStyle()).copyWith(
      fontFeatures: _tabular,
      fontFamilyFallback: const ['Spline Sans Mono'],
    );
  }
}

extension TabularX on TextStyle {
  TextStyle get tabular =>
      copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
