import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/features/dashboard/presentation/home_screen.dart';
import 'package:subs_list/features/settings/presentation/settings_screen.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_screen.dart';

typedef AppDestinationBuilder =
    Widget Function(BuildContext context, GoRouterState state);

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
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    builder: (context, state) => const HomeScreen(),
  ),
  AppDestination(
    label: 'Subscriptions',
    path: '/subscriptions',
    icon: Icons.subscriptions_outlined,
    selectedIcon: Icons.subscriptions,
    builder: (context, state) => const SubscriptionsScreen(),
  ),
  AppDestination(
    label: 'Settings',
    path: '/settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    builder: (context, state) => const SettingsScreen(),
  ),
];
