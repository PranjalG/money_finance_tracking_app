import 'package:expense_tracker/core/dates/date_range.dart';
import 'package:intl/intl.dart';

/// "Today", "Yesterday", or a date such as "19 Oct 2026".
String dayTitle(DateTime day, {DateTime? now}) {
  final today = dateOnly(now ?? DateTime.now());
  final date = dateOnly(day);
  if (date == today) return 'Today';
  if (date == DateTime(today.year, today.month, today.day - 1)) {
    return 'Yesterday';
  }
  return DateFormat('d MMM y').format(date);
}

/// Secondary text next to [dayTitle]: the date for today and yesterday,
/// otherwise the weekday.
String daySubtitle(DateTime day, {DateTime? now}) {
  final title = dayTitle(day, now: now);
  return title == 'Today' || title == 'Yesterday'
      ? DateFormat('d MMM').format(day)
      : DateFormat.EEEE().format(day);
}

/// Date and time for a form field, e.g. "Today, 9:42 AM".
String dateTimeLabel(DateTime value, {DateTime? now}) =>
    '${dayTitle(value, now: now)}, ${DateFormat.jm().format(value)}';
