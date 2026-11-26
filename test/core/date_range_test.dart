import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('monthRange covers the calendar month, including December', () {
    expect(
      monthRange(DateTime(2026, 2, 14, 9)),
      (from: DateTime(2026, 2), to: DateTime(2026, 3)),
    );
    expect(
      monthRange(DateTime(2026, 12, 31)),
      (from: DateTime(2026, 12), to: DateTime(2027)),
    );
  });

  test('weekRange runs Monday to Sunday', () {
    // 26 Nov 2026 is a Thursday.
    final range = weekRange(DateTime(2026, 11, 26, 18));
    expect(range.from, DateTime(2026, 11, 23));
    expect(range.to, DateTime(2026, 11, 30));
  });

  test('daysIn lists each day once, across a month boundary', () {
    final days = daysIn((from: DateTime(2026, 1, 30), to: DateTime(2026, 2, 2)));
    expect(days, [
      DateTime(2026, 1, 30),
      DateTime(2026, 1, 31),
      DateTime(2026, 2, 1),
    ]);
  });
}
