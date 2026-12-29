import 'package:flutter_test/flutter_test.dart';
import 'package:subs_list/core/formatting/calendar_date.dart';

void main() {
  test('shortDate formats the mockup "Dec 27, 2026"', () {
    expect(shortDate(DateTime(2026, 12, 27, 9, 30)), 'Dec 27, 2026');
    expect(shortDate(DateTime(2027, 1, 5)), 'Jan 5, 2027');
  });

  test('daysBetween counts calendar days whatever the clock says', () {
    expect(
      daysBetween(DateTime(2026, 12, 24, 12), DateTime(2026, 12, 26, 9)),
      2,
    );
    expect(daysBetween(DateTime(2026, 12, 26), DateTime(2026, 12, 24)), -2);
    expect(daysBetween(DateTime(2026, 12, 26), DateTime(2026, 12, 26)), 0);
    // Across the US spring-forward night, a local-midnight span is 23 hours.
    expect(daysBetween(DateTime(2027, 3, 13), DateTime(2027, 3, 20)), 7);
    expect(daysBetween(DateTime(2027, 3, 14), DateTime(2027, 3, 15)), 1);
  });
}
