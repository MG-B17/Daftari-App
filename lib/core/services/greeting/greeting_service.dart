import '../date/date_service.dart';

/// Local-time greeting periods used across the application.
enum GreetingPeriod { morning, afternoon, evening }

/// Atomic greeting period and next local boundary computed from a single clock
/// reading.
final class GreetingSnapshot {
  const GreetingSnapshot({
    required this.period,
    required this.nextBoundary,
    required this.durationUntilNextBoundary,
  });

  final GreetingPeriod period;
  final DateTime nextBoundary;
  final Duration durationUntilNextBoundary;
}

/// Resolves the current local-time greeting period and the next local calendar
/// boundary where that period changes.
class GreetingService {
  const GreetingService(this._dateService);

  final DateService _dateService;

  static const int morningStartHour = 5;
  static const int afternoonStartHour = 12;
  static const int eveningStartHour = 18;

  /// Evaluates the current greeting period and next local calendar boundary
  /// from a single clock reading so they cannot straddle a boundary.
  GreetingSnapshot evaluate([DateTime? from]) {
    final local = (from ?? _dateService.now()).toLocal();
    final period = periodFor(local);
    final boundary = nextBoundary(local);
    final delay = boundary.difference(local);
    return GreetingSnapshot(
      period: period,
      nextBoundary: boundary,
      durationUntilNextBoundary: delay.isNegative ? Duration.zero : delay,
    );
  }

  /// Returns the greeting period for the current local time.
  GreetingPeriod currentPeriod() => periodFor(_dateService.now());

  /// Returns the greeting period for [dateTime] in local time.
  GreetingPeriod periodFor(DateTime dateTime) {
    final hour = dateTime.toLocal().hour;
    if (hour >= morningStartHour && hour < afternoonStartHour) {
      return GreetingPeriod.morning;
    }
    if (hour >= afternoonStartHour && hour < eveningStartHour) {
      return GreetingPeriod.afternoon;
    }
    return GreetingPeriod.evening;
  }

  /// Returns the next local calendar boundary after [from] (defaults to now).
  ///
  /// Uses local calendar arithmetic so daylight-saving transitions resolve to
  /// the exact local wall-clock hour rather than fixed 24-hour offsets.
  DateTime nextBoundary([DateTime? from]) {
    final local = (from ?? _dateService.now()).toLocal();
    if (local.hour < morningStartHour) {
      return DateTime(local.year, local.month, local.day, morningStartHour);
    }
    if (local.hour < afternoonStartHour) {
      return DateTime(local.year, local.month, local.day, afternoonStartHour);
    }
    if (local.hour < eveningStartHour) {
      return DateTime(local.year, local.month, local.day, eveningStartHour);
    }
    return DateTime(local.year, local.month, local.day + 1, morningStartHour);
  }

  /// Returns the duration until the next local calendar boundary from [from]
  /// (defaults to now).
  Duration durationUntilNextBoundary([DateTime? from]) =>
      evaluate(from).durationUntilNextBoundary;
}
