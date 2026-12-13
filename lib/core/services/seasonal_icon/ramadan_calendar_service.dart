/// Provider returning the current local [DateTime].
typedef NowProvider = DateTime Function();

/// Inclusive Gregorian calendar date range for a single Ramadan season.
class RamadanDateRange {
  const RamadanDateRange({
    required this.hijriYear,
    required this.startYear,
    required this.startMonth,
    required this.startDay,
    required this.endYear,
    required this.endMonth,
    required this.endDay,
  });

  final int hijriYear;
  final int startYear;
  final int startMonth;
  final int startDay;
  final int endYear;
  final int endMonth;
  final int endDay;

  /// Inclusive count of calendar days in this Ramadan window (before any buffer).
  int get durationDays {
    final start = DateTime.utc(startYear, startMonth, startDay);
    final end = DateTime.utc(endYear, endMonth, endDay);
    return end.difference(start).inDays + 1;
  }

  /// Returns `true` when the local calendar date ([year], [month], [day])
  /// falls within this inclusive range expanded by [bufferDays] on each side.
  bool containsCalendarDate(
    int year,
    int month,
    int day, {
    int bufferDays = 0,
  }) {
    final candidate = DateTime.utc(year, month, day);
    final start = DateTime.utc(
      startYear,
      startMonth,
      startDay,
    ).subtract(Duration(days: bufferDays));
    final end = DateTime.utc(
      endYear,
      endMonth,
      endDay,
    ).add(Duration(days: bufferDays));
    return !candidate.isBefore(start) && !candidate.isAfter(end);
  }
}

/// Pure-Dart service that determines whether a local calendar date falls within
/// Ramadan using a const lookup table.
///
/// Dates follow the **Umm al-Qura calendar** (official Saudi civil calendar)
/// for Hijri years 1447 AH – 1458 AH (Gregorian 2026 – 2036, 12 seasons
/// including both 1451 AH and 1452 AH in Gregorian 2030).
///
/// Note on lunar sighting uncertainty: local crescent sightings can differ from
/// the Umm al-Qura calendar by **±1 day**. Adjust [moonSightingBufferDays] (or
/// inject [bufferDays]) if an extra buffer around the boundary is ever desired.
/// Dates outside the table conservatively return `false` (default icon).
class RamadanCalendarService {
  RamadanCalendarService({
    NowProvider? now,
    this.bufferDays = moonSightingBufferDays,
    this.windows = ramadanWindows,
  }) : assert(bufferDays >= 0, 'bufferDays must be non-negative'),
       _now = now ?? DateTime.now;

  /// Named buffer constant accounting for the known ±1 day moon-sighting
  /// uncertainty. Defaults to `0` so the icon tracks Umm al-Qura start/end
  /// dates without spilling into Eid al-Fitr.
  static const int moonSightingBufferDays = 0;

  /// Umm al-Qura Ramadan start/end dates (1 Ramadan through 29/30 Ramadan,
  /// inclusive) for 2026 – 2036 (1447 AH – 1458 AH).
  static const List<RamadanDateRange> ramadanWindows = [
    RamadanDateRange(
      hijriYear: 1447,
      startYear: 2026,
      startMonth: 2,
      startDay: 18,
      endYear: 2026,
      endMonth: 3,
      endDay: 19,
    ),
    RamadanDateRange(
      hijriYear: 1448,
      startYear: 2027,
      startMonth: 2,
      startDay: 8,
      endYear: 2027,
      endMonth: 3,
      endDay: 8,
    ),
    RamadanDateRange(
      hijriYear: 1449,
      startYear: 2028,
      startMonth: 1,
      startDay: 28,
      endYear: 2028,
      endMonth: 2,
      endDay: 25,
    ),
    RamadanDateRange(
      hijriYear: 1450,
      startYear: 2029,
      startMonth: 1,
      startDay: 16,
      endYear: 2029,
      endMonth: 2,
      endDay: 13,
    ),
    RamadanDateRange(
      hijriYear: 1451,
      startYear: 2030,
      startMonth: 1,
      startDay: 5,
      endYear: 2030,
      endMonth: 2,
      endDay: 3,
    ),
    RamadanDateRange(
      hijriYear: 1452,
      startYear: 2030,
      startMonth: 12,
      startDay: 26,
      endYear: 2031,
      endMonth: 1,
      endDay: 23,
    ),
    RamadanDateRange(
      hijriYear: 1453,
      startYear: 2031,
      startMonth: 12,
      startDay: 15,
      endYear: 2032,
      endMonth: 1,
      endDay: 13,
    ),
    RamadanDateRange(
      hijriYear: 1454,
      startYear: 2032,
      startMonth: 12,
      startDay: 4,
      endYear: 2033,
      endMonth: 1,
      endDay: 1,
    ),
    RamadanDateRange(
      hijriYear: 1455,
      startYear: 2033,
      startMonth: 11,
      startDay: 23,
      endYear: 2033,
      endMonth: 12,
      endDay: 22,
    ),
    RamadanDateRange(
      hijriYear: 1456,
      startYear: 2034,
      startMonth: 11,
      startDay: 12,
      endYear: 2034,
      endMonth: 12,
      endDay: 11,
    ),
    RamadanDateRange(
      hijriYear: 1457,
      startYear: 2035,
      startMonth: 11,
      startDay: 1,
      endYear: 2035,
      endMonth: 11,
      endDay: 30,
    ),
    RamadanDateRange(
      hijriYear: 1458,
      startYear: 2036,
      startMonth: 10,
      startDay: 20,
      endYear: 2036,
      endMonth: 11,
      endDay: 18,
    ),
  ];

  final NowProvider _now;
  final int bufferDays;
  final List<RamadanDateRange> windows;

  /// Returns `true` if [date] (or the current local date from the injected
  /// clock) falls within a known Ramadan window in local calendar time.
  bool isRamadan([DateTime? date]) {
    final local = (date ?? _now()).toLocal();
    for (final window in windows) {
      if (window.containsCalendarDate(
        local.year,
        local.month,
        local.day,
        bufferDays: bufferDays,
      )) {
        return true;
      }
    }
    return false;
  }
}
