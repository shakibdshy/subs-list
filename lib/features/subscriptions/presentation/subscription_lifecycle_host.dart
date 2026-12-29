import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';
import 'package:subs_list/core/notifications/reminder_providers.dart';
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
  Timer? _clockTimer;
  late String _clockSignature;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clockSignature = _signatureFor(ref.read(nowProvider)());
    _clockTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) => _checkClockChange(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _normalizeAndSync());
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _clockSignature = _signatureFor(ref.read(nowProvider)());
      _normalizeAndSync();
    }
  }

  void _checkClockChange() {
    if (!mounted) return;
    final signature = _signatureFor(ref.read(nowProvider)());
    if (signature == _clockSignature) return;
    _clockSignature = signature;
    _normalizeAndSync();
  }

  String _signatureFor(DateTime now) {
    final local = now.toLocal();
    final timezone = ref.read(localTimeZoneSignatureProvider)(local);
    return '${formatIsoDate(dateOnly(local))}|$timezone';
  }

  Future<void> _normalizeAndSync() async {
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
        ref.invalidate(notificationPermissionStatusProvider);
      }
    }
    if (!mounted) return;
    await ref.read(reminderSyncControllerProvider).sync();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
