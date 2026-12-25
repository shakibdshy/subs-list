import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/time/clock_providers.dart';
import 'package:subs_list/features/subscriptions/presentation/subscriptions_providers.dart';

class SubscriptionLifecycleHost extends ConsumerStatefulWidget {
  const SubscriptionLifecycleHost({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<SubscriptionLifecycleHost> createState() =>
      _SubscriptionLifecycleHostState();
}

class _SubscriptionLifecycleHostState
    extends ConsumerState<SubscriptionLifecycleHost>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _normalizeSchedules());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _normalizeSchedules();
    }
  }

  Future<void> _normalizeSchedules() async {
    if (!mounted) return;
    try {
      final now = ref.read(nowProvider)();
      await ref
          .read(subscriptionRepositoryProvider)
          .normalizeSchedules(today: dateOnly(now));
    } catch (_) {
      // Normalization failure must not block using the app.
    } finally {
      if (mounted) {
        ref.invalidate(currentDateProvider);
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
