/// Inclusive calendar date window evaluated in Egypt (`Africa/Cairo`) time.
class SeasonalIconWindow {
  const SeasonalIconWindow({
    required this.startYear,
    required this.startMonth,
    required this.startDay,
    required this.endYear,
    required this.endMonth,
    required this.endDay,
  });

  /// Owner-approved Ramadan 2027 window for Egypt (`Africa/Cairo`):
  /// 2027-02-08 through 2027-03-08 inclusive (29 days), restoring default on
  /// 2027-03-09.
  static const ramadan2027Egypt = SeasonalIconWindow(
    startYear: 2027,
    startMonth: 2,
    startDay: 8,
    endYear: 2027,
    endMonth: 3,
    endDay: 8,
  );

  final int startYear;
  final int startMonth;
  final int startDay;
  final int endYear;
  final int endMonth;
  final int endDay;

  int get _startKey => _dateKey(startYear, startMonth, startDay);
  int get _endKey => _dateKey(endYear, endMonth, endDay);

  /// Inclusive count of calendar days covered by this window.
  int get durationDays {
    final start = DateTime.utc(startYear, startMonth, startDay);
    final end = DateTime.utc(endYear, endMonth, endDay);
    return end.difference(start).inDays + 1;
  }

  /// Returns `true` when [instant] falls within this inclusive window in
  /// `Africa/Cairo` time.
  bool contains(DateTime instant) {
    final cairoDate = cairoCalendarDate(instant);
    final key = _dateKey(cairoDate.year, cairoDate.month, cairoDate.day);
    return key >= _startKey && key <= _endKey;
  }

  /// Converts [instant] to its calendar date in `Africa/Cairo` time.
  static ({int year, int month, int day}) cairoCalendarDate(DateTime instant) {
    final utc = instant.toUtc();
    final cairoWall = utc.add(cairoUtcOffset(utc));
    return (year: cairoWall.year, month: cairoWall.month, day: cairoWall.day);
  }

  /// Computes Egypt's `Africa/Cairo` UTC offset for [utcInstant].
  ///
  /// Egypt observes EET (UTC+2) in winter and EEST (UTC+3) from the last
  /// Friday of April at 00:00 EET (22:00 UTC on the preceding Thursday) until
  /// the last Thursday of October at 24:00 EEST (21:00 UTC on that Thursday).
  static Duration cairoUtcOffset(DateTime utcInstant) {
    final utc = utcInstant.toUtc();
    final year = utc.year;
    final dstStartUtc = _lastWeekdayOfMonth(
      year,
      DateTime.april,
      DateTime.friday,
    ).subtract(const Duration(hours: 2));
    final dstEndUtc = _lastWeekdayOfMonth(
      year,
      DateTime.october,
      DateTime.thursday,
    ).add(const Duration(hours: 21));
    final isDst = !utc.isBefore(dstStartUtc) && utc.isBefore(dstEndUtc);
    return isDst ? const Duration(hours: 3) : const Duration(hours: 2);
  }

  static DateTime _lastWeekdayOfMonth(int year, int month, int weekday) {
    final lastDayOfMonth = DateTime.utc(year, month + 1, 0);
    final delta = (lastDayOfMonth.weekday - weekday) % 7;
    return lastDayOfMonth.subtract(Duration(days: delta));
  }

  static int _dateKey(int year, int month, int day) =>
      year * 10000 + month * 100 + day;
}
