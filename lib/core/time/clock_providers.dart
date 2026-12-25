import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';

typedef NowProvider = DateTime Function();

final nowProvider = Provider<NowProvider>((ref) => DateTime.now);

final currentDateProvider = Provider<DateTime>((ref) {
  return dateOnly(ref.read(nowProvider)());
});
