import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';

final todayProvider = Provider<DateTime>((ref) {
  return dateOnly(DateTime.now());
});
