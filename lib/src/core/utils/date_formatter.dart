import 'package:intl/intl.dart';

/// Formats a date for display in expense lists.
/// Shows "Today" for today, "Yesterday" for yesterday, otherwise formatted date.
String formatExpenseDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);
  final yesterday = today.subtract(const Duration(days: 1));

  if (dateOnly == today) {
    return 'Today ${DateFormat('h:mm a').format(date)}';
  } else if (dateOnly == yesterday) {
    return 'Yesterday ${DateFormat('h:mm a').format(date)}';
  } else {
    return DateFormat('MMM d, h:mm a').format(date);
  }
}

/// Formats a date for display in date picker fields.
/// Format: "MMM d, y" (e.g., "Nov 17, 2025")
String formatDatePicker(DateTime date) {
  return DateFormat('MMM d, y').format(date);
}
