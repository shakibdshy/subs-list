import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/features/dashboard/presentation/calendar_screen.dart';
import 'package:subs_list/features/dashboard/presentation/home_screen.dart';
import 'package:subs_list/features/settings/presentation/settings_screen.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_screen.dart';

typedef AppDestinationBuilder = Widget Function(
  BuildContext context,
  GoRouterState state,
);

class AppDestination {
  const AppDestination({
    required this.label,
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.builder,
  });

  final String label;
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final AppDestinationBuilder builder;
}

final List<AppDestination> appDestinations = [
  AppDestination(
    label: 'Home',
    path: '/',
    icon: AppIcons.home,
    selectedIcon: AppIcons.home,
    builder: (context, state) => const HomeScreen(),
  ),
  AppDestination(
    label: 'Calendar',
    path: '/calendar',
    icon: AppIcons.calendarMonth,
    selectedIcon: AppIcons.calendarMonth,
    builder: (context, state) => const CalendarScreen(),
  ),
  AppDestination(
    label: 'Subscriptions',
    path: '/subscriptions',
    icon: AppIcons.receiptLong,
    selectedIcon: AppIcons.receiptLong,
    builder: (context, state) => const SubscriptionsScreen(),
  ),
  AppDestination(
    label: 'Settings',
    path: '/settings',
    icon: AppIcons.settings,
    selectedIcon: AppIcons.settings,
    builder: (context, state) => const SettingsScreen(),
  ),
];
