import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/app_destinations.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class AppShell extends ConsumerWidget {
  const AppShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const wideLayoutBreakpoint = 768.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWide = MediaQuery.sizeOf(context).width >= wideLayoutBreakpoint;

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 240,
              child: _DesktopSidebar(navigationShell: navigationShell),
            ),
            Expanded(
              child: AmbientBackdrop(
                child: SafeArea(left: false, child: navigationShell),
              ),
            ),
          ],
        ),
      );
    }

    final title = switch (navigationShell.currentIndex) {
      0 => 'Subs List',
      1 => 'Calendar',
      2 => 'Subscriptions',
      _ => 'Settings',
    };

    return Scaffold(
      extendBody: true,
      backgroundColor: Colors.transparent,
      body: AmbientBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              _MobileTopBar(title: title),
              Expanded(child: navigationShell),
            ],
          ),
        ),
      ),
      floatingActionButton: _GlassFab(
        onPressed: () => context.push('/subscriptions/new'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _GlassBottomNav(navigationShell: navigationShell),
    );
  }
}

class _DesktopSidebar extends ConsumerWidget {
  const _DesktopSidebar({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.calm;
    final activeCount = (ref.watch(subscriptionsProvider).value ?? const [])
        .where((subscription) => subscription.status.name == 'active')
        .length;
    final currency = ref.watch(baseCurrencyProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Mockup: `bg-surface-container-low/70` with a `border-r white/50`.
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: DecoratedBox(
          key: const Key('desktop-sidebar'),
          decoration: BoxDecoration(
            color: p.surfaceContainerLow.withValues(
              alpha: isDark ? 0.65 : 0.70,
            ),
            border: Border(
              right: BorderSide(
                color: context.whiteRim(light: 0.50, dark: 0.10),
              ),
            ),
          ),
          child: SafeArea(
            right: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: p.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                blurRadius: 4,
                                offset: Offset(0, 1),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            AppIcons.layers,
                            size: 20,
                            color: p.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Subs List',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(color: p.onSurface),
                              ),
                              Text(
                                'Local Ledger',
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(color: p.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Mockup: stadium nav pills with a hover tint. A plain
                  // NavigationRail was used here first, but its destination
                  // ink paints a rectangle over the rounded pills.
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (
                            var index = 0;
                            index < appDestinations.length;
                            index++
                          )
                            _DesktopNavItem(
                              destination: appDestinations[index],
                              selected:
                                  index == navigationShell.currentIndex,
                              onTap: () {
                                navigationShell.goBranch(
                                  index,
                                  initialLocation:
                                      index == navigationShell.currentIndex,
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    key: const Key('sidebar-on-device-card'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      // Mockup: `rounded-lg bg-surface-container-lowest/70
                      // border-white/60`.
                      color: isDark
                          ? p.surfaceContainer.withValues(alpha: 0.60)
                          : p.surfaceContainerLowest.withValues(alpha: 0.70),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: context.whiteRim(light: 0.60, dark: 0.10),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(AppIcons.verifiedUser, size: 18, color: p.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'On-device only',
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(color: p.onSurface),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$activeCount active · ${currency.code} ${currency.symbol}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(color: p.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DesktopNavItem extends StatelessWidget {
  const _DesktopNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final color = selected ? p.onSecondaryContainer : p.onSurfaceVariant;
    return Semantics(
      label: destination.label,
      button: true,
      selected: selected,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            key: Key('sidebar-nav-${destination.label.toLowerCase()}'),
            borderRadius: BorderRadius.circular(999),
            onTap: onTap,
            // Mockup: `hover:bg-surface-container/60` behind the stadium.
            hoverColor: p.surfaceContainer.withValues(alpha: 0.60),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected
                    ? p.secondaryContainer.withValues(alpha: 0.85)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                children: [
                  Icon(
                    selected ? destination.selectedIcon : destination.icon,
                    size: 20,
                    color: color,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      destination.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(color: color),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileTopBar extends ConsumerWidget {
  const _MobileTopBar({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.calm;
    final currency = ref.watch(baseCurrencyProvider);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: p.glassLowFill,
            border: Border(bottom: BorderSide(color: p.cardBorder)),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: p.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(
                  AppIcons.layers,
                  size: 18,
                  color: p.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(color: p.onSurface),
                ),
              ),
              const SizedBox(width: 4),
              const ThemeToggleButton(compact: true),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: p.glassLowFill,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: p.cardBorder),
                ),
                child: Text(
                  '${currency.code} ${currency.symbol}',
                  style: CalmText.mono(
                    context,
                    color: p.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassBottomNav extends StatelessWidget {
  const _GlassBottomNav({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: p.glassLowFill,
            border: Border(top: BorderSide(color: p.cardBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: (index) {
                  navigationShell.goBranch(
                    index,
                    initialLocation: index == navigationShell.currentIndex,
                  );
                },
                destinations: [
                  for (final destination in appDestinations)
                    NavigationDestination(
                      icon: Icon(destination.icon, size: 22),
                      selectedIcon: Icon(destination.selectedIcon, size: 22),
                      label: destination.label,
                      tooltip: destination.label,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassFab extends StatelessWidget {
  const _GlassFab({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    return Tooltip(
      message: 'Add subscription',
      child: Semantics(
        button: true,
        label: 'Add subscription',
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: p.cardShadow,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Material(
                color: p.primary.withValues(alpha: 0.92),
                child: InkWell(
                  key: const Key('add-subscription-button'),
                  onTap: onPressed,
                  child: SizedBox(
                    width: 56,
                    height: 56,
                    child: Icon(AppIcons.add, size: 24, color: p.onPrimary),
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
