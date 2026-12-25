import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/router.dart';
import 'package:subs_list/app/startup_screens.dart';
import 'package:subs_list/app/theme.dart';
import 'package:subs_list/features/onboarding/presentation/onboarding_screen.dart';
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
          onRetry: () => ref.invalidate(appSettingsProvider),
        ),
      ),
      data: (settings) {
        final themeMode = settings.themePreference.materialThemeMode;

        if (!settings.onboardingComplete) {
          return _AppMaterial(
            key: const ValueKey('onboarding'),
            themeMode: themeMode,
            home: OnboardingScreen(
              initialBaseCurrencyCode: settings.baseCurrencyCode,
            ),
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

class _AppMaterial extends StatelessWidget {
  const _AppMaterial({
    required this.home,
    this.themeMode = ThemeMode.system,
    super.key,
  });

  final Widget home;
  final ThemeMode themeMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Subs List',
      debugShowCheckedModeBanner: false,
      theme: SubsListTheme.light,
      darkTheme: SubsListTheme.dark,
      themeMode: themeMode,
      onGenerateRoute: (settings) => MaterialPageRoute<void>(
        builder: (_) => home,
      ),
      onGenerateInitialRoutes: (initialRoute) => [
        MaterialPageRoute<void>(builder: (_) => home),
      ],
    );
  }
}
