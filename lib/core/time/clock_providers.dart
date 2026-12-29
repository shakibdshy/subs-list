import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';

typedef NowProvider = DateTime Function();
typedef LocalTimeZoneSignature = String Function(DateTime localNow);

final nowProvider = Provider<NowProvider>((ref) => DateTime.now);

final localTimeZoneSignatureProvider = Provider<LocalTimeZoneSignature>((
  ref,
) {
  return (localNow) =>
      '${localNow.timeZoneOffset.inMinutes}|${localNow.timeZoneName}';
});

final currentDateProvider = Provider<DateTime>((ref) {
  return dateOnly(ref.read(nowProvider)());
});
