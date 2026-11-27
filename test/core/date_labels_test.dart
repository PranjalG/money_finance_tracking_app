import 'package:expense_tracker/core/dates/date_labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 26, 15);

  test('today and yesterday get names, with the date as subtitle', () {
    expect(dayTitle(DateTime(2026, 11, 26, 9), now: now), 'Today');
    expect(daySubtitle(DateTime(2026, 11, 26, 9), now: now), '26 Nov');
    expect(dayTitle(DateTime(2026, 11, 25, 23), now: now), 'Yesterday');
  });

  test('older days show the date, with the weekday as subtitle', () {
    expect(dayTitle(DateTime(2026, 11, 19), now: now), '19 Nov 2026');
    expect(daySubtitle(DateTime(2026, 11, 19), now: now), 'Thursday');
  });

  test('yesterday works across a month boundary', () {
    expect(
      dayTitle(DateTime(2026, 11, 30), now: DateTime(2026, 12, 1, 8)),
      'Yesterday',
    );
  });

  test('form label combines day and time', () {
    expect(dateTimeLabel(DateTime(2026, 11, 26, 9, 42), now: now), 'Today, 9:42\u202fAM');
    // intl puts a narrow no-break space (U+202F) before AM/PM.
  });
}
