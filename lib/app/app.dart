import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/retry_providers.dart';
import 'package:subs_list/app/router.dart';
import 'package:subs_list/app/startup_screens.dart';
import 'package:subs_list/app/theme.dart';
import 'package:subs_list/features/onboarding/presentation/onboarding_screen.dart';
import 'package:subs_list/features/privacy/presentation/privacy_policy_screen.dart';
import 'package:subs_list/features/privacy/presentation/support_screen.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscription_lifecycle_host.dart';

class SubsListApp extends ConsumerWidget {
  const SubsListApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(appSettingsProvider);

    return settingsAsync.when(
      loading: () => const _AppMaterial(
        key: ValueKey('startup-loading'),
        home: AppLoadingScreen(),
      ),
      error: (error, stackTrace) => _AppMaterial(
        key: const ValueKey('startup-error'),
        home: AppLoadErrorScreen(
          error: error,
          onRetry: () => retrySettingsAndDatabase(ref),
        ),
      ),
      data: (settings) {
        final themeMode = settings.themePreference.materialThemeMode;

        if (!settings.onboardingComplete) {
          return _OnboardingApp(
            key: const ValueKey('onboarding'),
            initialBaseCurrencyCode: settings.baseCurrencyCode,
            themeMode: themeMode,
          );
        }

        return MaterialApp.router(
          title: 'Subs List',
          debugShowCheckedModeBanner: false,
          theme: SubsListTheme.light,
          darkTheme: SubsListTheme.dark,
          themeMode: themeMode,
          routerConfig: ref.watch(appRouterProvider),
          builder: (context, child) {
            return SubscriptionLifecycleHost(
              child: child ?? const SizedBox.shrink(),
            );
          },
        );
      },
    );
  }
}

class _OnboardingApp extends StatefulWidget {
  const _OnboardingApp({
    required this.initialBaseCurrencyCode,
    required this.themeMode,
    super.key,
  });

  final String initialBaseCurrencyCode;
  final ThemeMode themeMode;

  @override
  State<_OnboardingApp> createState() => _OnboardingAppState();
}

class _OnboardingAppState extends State<_OnboardingApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    final routeName = kIsWeb
        ? Uri.base.path
        : WidgetsBinding.instance.platformDispatcher.defaultRouteName;
    final publicLocation = switch (routeName) {
      '/privacy' => '/privacy',
      '/support' => '/support',
      _ => '/',
    };
    _router = GoRouter(
      initialLocation: publicLocation,
      overridePlatformDefaultLocation: true,
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => OnboardingScreen(
            initialBaseCurrencyCode: widget.initialBaseCurrencyCode,
          ),
        ),
        GoRoute(
          path: '/privacy',
          builder: (context, state) => const PrivacyPolicyScreen(),
        ),
        GoRoute(
          path: '/support',
          builder: (context, state) => const SupportScreen(),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Subs List',
      debugShowCheckedModeBanner: false,
      theme: SubsListTheme.light,
      darkTheme: SubsListTheme.dark,
      themeMode: widget.themeMode,
      routerConfig: _router,
    );
  }
}

class _AppMaterial extends StatelessWidget {
  const _AppMaterial({required this.home, super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Subs List',
      debugShowCheckedModeBanner: false,
      theme: SubsListTheme.light,
      darkTheme: SubsListTheme.dark,
      themeMode: ThemeMode.system,
      onGenerateRoute: (settings) =>
          MaterialPageRoute<void>(builder: (_) => home),
      onGenerateInitialRoutes: (initialRoute) => [
        MaterialPageRoute<void>(builder: (_) => home),
      ],
    );
  }
}
