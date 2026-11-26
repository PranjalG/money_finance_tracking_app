/// A span of time from [from] (inclusive) to [to] (exclusive), in local time.
typedef DateRange = ({DateTime from, DateTime to});

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// The calendar month containing [value].
DateRange monthRange(DateTime value) => (
      from: DateTime(value.year, value.month),
      to: DateTime(value.year, value.month + 1),
    );

/// The Monday-to-Sunday week containing [value].
DateRange weekRange(DateTime value) {
  final from = DateTime(value.year, value.month, value.day - (value.weekday - 1));
  return (from: from, to: DateTime(from.year, from.month, from.day + 7));
}

/// Each calendar day in [range], at local midnight.
Iterable<DateTime> daysIn(DateRange range) sync* {
  var day = dateOnly(range.from);
  while (day.isBefore(range.to)) {
    yield day;
    day = DateTime(day.year, day.month, day.day + 1);
  }
}
