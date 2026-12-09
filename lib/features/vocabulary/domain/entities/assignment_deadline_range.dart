/// Inclusive calendar dates, matching the components displayed on the card.
final class AssignmentDeadlineRange {
  AssignmentDeadlineRange(DateTime start, DateTime end)
    : start = _day(start),
      end = _day(end) {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('End date must not precede start date');
    }
  }

  final DateTime start, end;

  static DateTime _day(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  bool contains(DateTime? deadline) {
    if (deadline == null) return false;
    final day = _day(deadline);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}
