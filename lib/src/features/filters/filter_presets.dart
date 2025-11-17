import '../../data/models/filter_range.dart';

class FilterPresets {
  const FilterPresets._();

  static FilterRange thisMonth() {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(
      now.year,
      now.month + 1,
      1,
    ).subtract(const Duration(seconds: 1));
    return FilterRange(
      id: 'this_month',
      label: 'This month',
      start: start,
      end: end,
    );
  }

  static FilterRange last7Days() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final start = end.subtract(const Duration(days: 6));
    return FilterRange(
      id: 'last_7_days',
      label: 'Last 7 days',
      start: start,
      end: end,
    );
  }

  static List<FilterRange> defaults() => [thisMonth(), last7Days()];
}
