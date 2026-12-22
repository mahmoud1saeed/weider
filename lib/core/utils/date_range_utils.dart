class DateRangeUtils {
  DateRangeUtils._();

  /// Returns the number of overlapping days between two date ranges.
  ///
  /// If [inclusive] is true,
  /// both start and end dates are counted.
  static int overlapDays({
    required DateTime start1,
    required DateTime end1,
    required DateTime start2,
    required DateTime end2,
    bool inclusive = true,
  }) {
    final range1Start = DateTime(start1.year, start1.month, start1.day);
    final range1End = DateTime(end1.year, end1.month, end1.day);

    final range2Start = DateTime(start2.year, start2.month, start2.day);
    final range2End = DateTime(end2.year, end2.month, end2.day);

    final overlapStart = range1Start.isAfter(range2Start)
        ? range1Start
        : range2Start;

    final overlapEnd = range1End.isBefore(range2End) ? range1End : range2End;

    if (overlapStart.compareTo(overlapEnd) > 0) {
      return 0;
    }

    final days = overlapEnd.difference(overlapStart).inDays;

    return inclusive ? days + 1 : days;
  }
}
