import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:subs_list/app/app_destinations.dart';
import 'package:subs_list/app/app_shell.dart';
import 'package:subs_list/features/privacy/presentation/privacy_policy_screen.dart';
import 'package:subs_list/features/privacy/presentation/support_screen.dart';
import 'package:subs_list/features/subscriptions/presentation/subscription_detail_screen.dart';
import 'package:subs_list/features/subscriptions/presentation/subscription_form_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});

GoRouter createAppRouter() {
  final webPath = Uri.base.path;
  return GoRouter(
    initialLocation: kIsWeb
        ? (webPath.isEmpty ? '/' : webPath)
        : null,
    routes: [
      GoRoute(
        path: '/privacy',
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: '/support',
        builder: (context, state) => const SupportScreen(),
      ),
      GoRoute(
        path: '/subscriptions/new',
        builder: (context, state) => const SubscriptionFormScreen(),
      ),
      GoRoute(
        path: '/subscriptions/:id/edit',
        builder: (context, state) => EditSubscriptionScreen(
          subscriptionId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/subscriptions/:id',
        builder: (context, state) => SubscriptionDetailScreen(
          subscriptionId: state.pathParameters['id']!,
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          for (final destination in appDestinations)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: destination.path,
                  builder: destination.builder,
                ),
              ],
            ),
        ],
      ),
    ],
  );
}
