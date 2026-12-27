import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/features/settings/domain/theme_preference.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

/// Soft emerald and terracotta atmospheric glows behind the glass shell.
class AmbientBackdrop extends StatelessWidget {
  const AmbientBackdrop({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.calm;
    final isCompact = MediaQuery.sizeOf(context).width < 768;

    Widget glow({
      required double size,
      required Color color,
      required double? left,
      required double? right,
      required double? top,
      required double? bottom,
    }) {
      return Positioned(
        left: left,
        right: right,
        top: top,
        bottom: bottom,
        child: IgnorePointer(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 72, sigmaY: 72),
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: palette.surface,
      child: ClipRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isCompact) ...[
              glow(
                size: 288,
                color: palette.backdropPrimary.withValues(alpha: 0.22),
                left: -80,
                right: null,
                top: -96,
                bottom: null,
              ),
              glow(
                size: 256,
                color: palette.backdropTertiary.withValues(alpha: 0.5),
                left: null,
                right: -80,
                top: 260,
                bottom: null,
              ),
              glow(
                size: 288,
                color: palette.backdropSecondary.withValues(alpha: 0.45),
                left: 96,
                right: null,
                top: null,
                bottom: 48,
              ),
            ] else ...[
              glow(
                size: 480,
                color: palette.backdropPrimary.withValues(alpha: 0.16),
                left: -96,
                right: null,
                top: -128,
                bottom: null,
              ),
              glow(
                size: 420,
                color: palette.backdropTertiary.withValues(alpha: 0.42),
                left: null,
                right: -96,
                top: 300,
                bottom: null,
              ),
              glow(
                size: 460,
                color: palette.backdropSecondary.withValues(alpha: 0.38),
                left: 360,
                right: null,
                top: null,
                bottom: -128,
              ),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

enum GlassStyle { regular, hero, low, dim }

/// Frosted Liquid Glass surface with a specular rim and soft ambient shadow.
class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = EdgeInsets.zero,
    this.radius = 16,
    this.style = GlassStyle.regular,
    this.blur = 24,
    this.borderRadius,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final GlassStyle style;
  final double blur;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final shape = borderRadius ?? BorderRadius.circular(radius);
    final isHero = style == GlassStyle.hero;
    final fill = switch (style) {
      GlassStyle.regular => p.cardFill,
      GlassStyle.hero => p.heroFill,
      GlassStyle.low => p.glassLowFill,
      GlassStyle.dim => p.glassDimFill,
    };
    final border = switch (style) {
      GlassStyle.regular => p.cardBorder,
      GlassStyle.hero => p.heroBorder,
      GlassStyle.low => p.glassLowBorder,
      GlassStyle.dim => p.glassLowBorder,
    };
    final shadow = switch (style) {
      GlassStyle.regular => p.cardShadow,
      GlassStyle.hero => p.heroShadow,
      GlassStyle.low => p.cardShadow,
      GlassStyle.dim => p.cardShadow,
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: [
          BoxShadow(
            color: shadow,
            blurRadius: isHero ? 32 : 24,
            offset: Offset(0, isHero ? 12 : 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            decoration: BoxDecoration(
              color: fill,
              borderRadius: shape,
              // Mockup: a flat fill behind a 1px rim. Its faint inset top
              // highlight (`shadow-[inset_0_1px_0_…]`) sits within a few
              // percent of the rim colour, and a rounded BoxDecoration cannot
              // mix border colours, so the uniform rim stands in for it.
              border: Border.all(color: border),
            ),
            padding: padding,
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

/// Small translucent inset panel used inside glass cards.
class GlassInset extends StatelessWidget {
  const GlassInset({
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 12,
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: p.inputFill,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: p.inputBorder),
      ),
      child: child,
    );
  }
}

class CalmPill extends StatelessWidget {
  const CalmPill({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    this.fontWeight,
    this.fontSize = 12,
    this.padding,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;

  /// Leading glyph; turns the plain pill into the mockup's chip-with-icon.
  final IconData? icon;
  final FontWeight? fontWeight;
  final double fontSize;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    // Mockup: a plain `px-2 py-0.5 label-sm` pill, or the `px-3 py-1
    // label-md` chip-with-icon when it leads with a glyph.
    final withIcon = icon != null;
    final lineHeight = withIcon ? 16.0 : 14.0;
    return Container(
      padding:
          padding ??
          EdgeInsets.symmetric(
            horizontal: withIcon ? 12 : 8,
            vertical: withIcon ? 4 : 2,
          ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final glyph?) ...[
            Icon(glyph, size: 16, color: foreground),
            const SizedBox(width: 6),
          ],
          // Flexible so a constrained pill ellipsizes instead of overflowing.
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: 'Instrument Sans',
                fontSize: fontSize,
                height: lineHeight / fontSize,
                fontWeight:
                    fontWeight ??
                    (withIcon ? FontWeight.w600 : FontWeight.w500),
                letterSpacing: withIcon ? 0.2 : 0.3,
                color: foreground,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class DueSoonBadge extends StatelessWidget {
  const DueSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return CalmPill(
      label: 'Due Soon',
      background: p.tertiaryContainer,
      foreground: p.onTertiaryContainer,
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final (bg, fg) = switch (status.toLowerCase()) {
      'active' => (p.successContainer, p.onSuccessContainer),
      'paused' => (p.warningContainer, p.onWarningContainer),
      _ => (p.surfaceContainerHighest, p.onSurfaceVariant),
    };
    return CalmPill(label: status, background: bg, foreground: fg);
  }
}

class CategoryBadge extends StatelessWidget {
  const CategoryBadge({required this.category, super.key});

  final String category;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return CalmPill(
      label: category,
      background: p.surfaceContainer,
      foreground: p.onSurfaceVariant,
    );
  }
}

/// Avatar for a Subscription: a service glyph or initial with a tonal fill.
class CalmAvatar extends StatelessWidget {
  const CalmAvatar({
    required this.name,
    this.category,
    this.size = 44,
    this.radius = 12,
    super.key,
  });

  final String name;
  final String? category;
  final double size;
  final double radius;

  static ({Color background, Color foreground, IconData? icon, String letter})
  avatarData(CalmPalette p, String name, String? category) {
    final lower = name.toLowerCase();
    final cat = (category ?? '').toLowerCase();
    if (lower.contains('icloud') || lower.contains('cloud')) {
      return (
        background: p.secondaryContainer,
        foreground: p.onSecondaryContainer,
        icon: AppIcons.cloud,
        letter: 'i',
      );
    }
    if (lower.contains('cursor')) {
      return (
        background: p.surfaceContainerHighest,
        foreground: p.onSurface,
        icon: AppIcons.deployedCode,
        letter: 'C',
      );
    }
    if (lower.contains('claude') || lower.contains('anthropic')) {
      return (
        background: p.tertiaryContainer,
        foreground: p.onTertiaryContainer,
        icon: AppIcons.autoAwesome,
        letter: 'A',
      );
    }
    if (lower.contains('netflix') ||
        lower.contains('youtube') ||
        cat.contains('stream') ||
        cat.contains('entertain')) {
      return (
        background: lower.contains('spotify')
            ? p.successContainer
            : p.errorContainer,
        foreground: lower.contains('spotify')
            ? p.onSuccessContainer
            : p.onErrorContainer,
        icon: null,
        letter: name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
      );
    }
    if (cat.contains('utilit')) {
      return (
        background: p.secondaryContainer,
        foreground: p.onSecondaryContainer,
        icon: AppIcons.cloud,
        letter: 'U',
      );
    }
    if (cat.contains('product') ||
        cat.contains('health') ||
        lower.contains('spotify')) {
      return (
        background: p.successContainer,
        foreground: p.onSuccessContainer,
        icon: null,
        letter: name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
      );
    }
    return (
      background: p.secondaryContainer,
      foreground: p.onSecondaryContainer,
      icon: null,
      letter: name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final data = avatarData(p, name, category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: data.background,
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: data.icon != null
          ? Icon(data.icon, size: size * 0.45, color: data.foreground)
          : Text(
              data.letter,
              style: TextStyle(
                fontFamily: 'Jost',
                fontSize: size * 0.36,
                height: 1,
                fontWeight: FontWeight.w600,
                color: data.foreground,
              ),
            ),
    );
  }
}

class CalmPrimaryButton extends StatelessWidget {
  const CalmPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final style = FilledButton.styleFrom(
      backgroundColor: p.primary,
      foregroundColor: p.onPrimary,
      disabledBackgroundColor: p.primary.withValues(alpha: 0.5),
      disabledForegroundColor: p.onPrimary.withValues(alpha: 0.7),
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Instrument Sans',
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
      ),
      elevation: 0,
    );
    final child = icon == null
        ? Text(label)
        : Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );
    final button = FilledButton(
      onPressed: onPressed,
      style: style,
      child: child,
    );
    // Without this an icon-less button hugs its label, ignoring `expand`.
    if (!expand) return button;
    return SizedBox(width: double.infinity, child: button);
  }
}

class CalmSecondaryButton extends StatelessWidget {
  const CalmSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: p.secondaryContainer.withValues(alpha: 0.85),
        foregroundColor: p.onSecondaryContainer,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        tapTargetSize: MaterialTapTargetSize.padded,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(
          fontFamily: 'Instrument Sans',
          fontSize: 12,
          height: 16 / 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        elevation: 0,
      ),
      child: icon == null
          ? Text(label)
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18),
                const SizedBox(width: 8),
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );
  }
}

class CalmCircleIconButton extends StatelessWidget {
  const CalmCircleIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.background,
    this.foreground,
    this.borderColor,
    this.iconSize = 18,
    this.visualSize,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final Color? background;
  final Color? foreground;
  final Color? borderColor;
  final double iconSize;
  final double? visualSize;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final Widget button;
    if (visualSize == null) {
      button = SizedBox(
        width: 48,
        height: 48,
        child: Material(
          color: background ?? p.glassLowFill,
          shape: CircleBorder(
            side: BorderSide(color: borderColor ?? p.cardBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            customBorder: const CircleBorder(),
            child: Center(
              child: Icon(
                icon,
                size: iconSize,
                color: foreground ?? p.onSurface,
              ),
            ),
          ),
        ),
      );
    } else {
      final size = visualSize!;
      button = Semantics(
        button: true,
        enabled: onPressed != null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: background ?? p.glassLowFill,
                  shape: BoxShape.circle,
                  border: Border.all(color: borderColor ?? p.cardBorder),
                ),
                child: Center(
                  child: Icon(
                    icon,
                    size: iconSize,
                    color: foreground ?? p.onSurface,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

/// Pill filter/segmented option with a 48dp hit area.
class FilterPill extends StatelessWidget {
  const FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(999),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                curve: Curves.easeOut,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 12 : 14,
                  vertical: compact ? 6 : 7,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? p.secondaryContainer.withValues(alpha: 0.85)
                      : p.glassLowFill,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: selected ? Colors.transparent : p.cardBorder,
                  ),
                ),
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Instrument Sans',
                    fontSize: compact ? 12 : 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.2,
                    color: selected
                        ? p.onSecondaryContainer
                        : p.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SegmentOption<T> {
  const SegmentOption({
    required this.value,
    required this.label,
    this.key,
    this.enabled = true,
  });

  final T value;
  final String label;
  final Key? key;
  final bool enabled;
}

class SegmentedToggle<T> extends StatelessWidget {
  const SegmentedToggle({
    required this.options,
    required this.selected,
    required this.onChanged,
    this.compact = false,
    super.key,
  });

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T>? onChanged;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Mockup: an inset track with a tinted segment for the selection.
    return Container(
      decoration: BoxDecoration(
        color: context.insetFill(light: 0.75, dark: 0.60),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.whiteRim(light: 0.40, dark: 0.10)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in options)
            Flexible(
              child: Semantics(
                button: true,
                selected: option.value == selected,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    key: option.key,
                    borderRadius: BorderRadius.circular(12),
                    onTap: option.enabled && onChanged != null
                        ? () => onChanged!(option.value)
                        : null,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: 48,
                        minWidth: 48,
                      ),
                      child: Center(
                        widthFactor: 1,
                        heightFactor: 1,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.easeOut,
                          margin: const EdgeInsets.all(4),
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 12 : 14,
                            vertical: compact ? 5 : 8,
                          ),
                          decoration: BoxDecoration(
                            color: option.value == selected
                                ? p.secondaryContainer.withValues(
                                    alpha: isDark ? 0.85 : 0.90,
                                  )
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            option.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // Mockup: label-sm.
                            style: TextStyle(
                              fontFamily: 'Instrument Sans',
                              fontSize: 12,
                              height: 14 / 12,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.3,
                              color: option.value == selected
                                  ? p.onSecondaryContainer
                                  : p.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Light/dark pill shown in desktop page headers.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.calm;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final target = isDark ? ThemePreference.light : ThemePreference.dark;

    Future<void> toggle() async {
      try {
        await ref.read(settingsControllerProvider).setThemePreference(target);
      } catch (_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save settings. Please try again.'),
          ),
        );
      }
    }

    if (compact) {
      return CalmCircleIconButton(
        key: const Key('shell-theme-toggle'),
        tooltip: 'Toggle dark mode',
        onPressed: toggle,
        icon: isDark ? AppIcons.lightMode : AppIcons.darkMode,
        iconSize: 18,
        background: p.glassLowFill,
        foreground: p.onSurface,
        borderColor: p.cardBorder,
      );
    }

    return Tooltip(
      message: 'Toggle dark mode',
      child: Semantics(
        button: true,
        label: 'Toggle dark mode',
        child: SizedBox(
          height: 48,
          child: Material(
            color: p.glassLowFill,
            shape: StadiumBorder(side: BorderSide(color: p.cardBorder)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const Key('header-theme-toggle'),
              onTap: toggle,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isDark ? AppIcons.lightMode : AppIcons.darkMode,
                      size: 18,
                      color: p.onSurface,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isDark ? 'Light' : 'Dark',
                      style: TextStyle(
                        fontFamily: 'Instrument Sans',
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: p.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Desktop page header with title, subtitle, theme toggle, and optional add.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    required this.title,
    required this.subtitle,
    this.addKey,
    this.showAdd = true,
    this.showTheme = true,
    this.actions,
    super.key,
  });

  final String title;
  final String subtitle;
  final Key? addKey;
  final bool showAdd;
  final bool showTheme;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 768) {
      return const SizedBox.shrink();
    }
    final theme = Theme.of(context);
    final p = context.calm;
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineLarge?.copyWith(color: p.onSurface),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: p.onSurfaceVariant,
          ),
        ),
      ],
    );
    final actionsRow = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.end,
      children: [
        if (showTheme) const ThemeToggleButton(),
        ...?actions,
        if (showAdd)
          CalmPrimaryButton(
            key: addKey,
            label: 'Add subscription',
            icon: AppIcons.add,
            onPressed: () => _openAdd(context),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // At narrow desktop widths or large text scales the actions would
        // starve the title column, so stack them under the heading instead.
        final stackActions =
            constraints.maxWidth < 560 ||
            MediaQuery.textScalerOf(context).scale(1) > 1.4;
        if (stackActions) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [titleBlock, const SizedBox(height: 12), actionsRow],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 16),
            actionsRow,
          ],
        );
      },
    );
  }

  void _openAdd(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    router?.push('/subscriptions/new');
  }
}

/// Maps a SubscriptionStatus label to its localized status badge colors.
Color statusForeground(CalmPalette p, String status) {
  return switch (status.toLowerCase()) {
    'active' => p.onSuccessContainer,
    'paused' => p.onWarningContainer,
    _ => p.onSurfaceVariant,
  };
}
