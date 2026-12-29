import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:subs_list/app/design/app_icons.dart';
import 'package:subs_list/app/design/tokens.dart';
import 'package:subs_list/core/widgets/calm_ui.dart';
import 'package:subs_list/features/settings/domain/currency.dart';
import 'package:subs_list/features/settings/presentation/currency_picker.dart';
import 'package:subs_list/features/settings/presentation/settings_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({required this.initialBaseCurrencyCode, super.key});

  final String initialBaseCurrencyCode;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late String _selectedBaseCurrencyCode;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _selectedBaseCurrencyCode = widget.initialBaseCurrencyCode;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.calm;
    final theme = Theme.of(context);
    final currency = CurrencyCatalog.byCode(_selectedBaseCurrencyCode);

    return AmbientBackdrop(
      child: Scaffold(
        key: const Key('onboarding-screen'),
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Builder(
                        builder: (context) {
                          final cacheSize =
                              (72 * MediaQuery.devicePixelRatioOf(context))
                                  .round();
                          return Image.asset(
                            'assets/branding/app_icon.png',
                            width: 72,
                            height: 72,
                            cacheWidth: cacheSize,
                            cacheHeight: cacheSize,
                            semanticLabel: 'Subs List',
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Welcome to Subs List',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: p.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Track your Subscriptions privately. Everything stays on '
                    'this device.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: p.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  GlassCard(
                    radius: 16,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Base Currency',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: p.onSurface,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Semantics(
                          button: true,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              key: const Key('onboarding-currency-selector'),
                              borderRadius: BorderRadius.circular(12),
                              onTap: _isSubmitting ? null : _chooseCurrency,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: p.inputFill,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: p.inputBorder),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            currency.displayLabel,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(color: p.onSurface),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            currency.symbol,
                                            style: CalmText.mono(
                                              context,
                                              color: p.onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      AppIcons.expandMore,
                                      color: p.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  GlassCard(
                    radius: 16,
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(AppIcons.lock, size: 20, color: p.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Local-only storage: your Subscription data stays '
                            'on this device and is not backed up. Uninstalling '
                            'the app or clearing browser storage deletes it.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: p.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton(
                      key: const Key('onboarding-privacy-policy'),
                      onPressed: _isSubmitting
                          ? null
                          : () => context.push('/privacy'),
                      style: TextButton.styleFrom(
                        foregroundColor: p.primary,
                        minimumSize: const Size(48, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: const Text('Privacy policy'),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    key: const Key('onboarding-get-started'),
                    onPressed: _isSubmitting ? null : _completeOnboarding,
                    style: FilledButton.styleFrom(
                      backgroundColor: p.primary,
                      foregroundColor: p.onPrimary,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Get started'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _chooseCurrency() async {
    final selected = await showCurrencyPicker(
      context,
      selectedCode: _selectedBaseCurrencyCode,
    );

    if (selected == null || !mounted) return;
    setState(() => _selectedBaseCurrencyCode = selected);
  }

  Future<void> _completeOnboarding() async {
    setState(() => _isSubmitting = true);

    try {
      await ref
          .read(settingsControllerProvider)
          .completeOnboarding(baseCurrencyCode: _selectedBaseCurrencyCode);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your settings. Please try again.'),
        ),
      );
    }
  }
}
