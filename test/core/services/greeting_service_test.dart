import 'package:daftariapp/core/services/date/date_service.dart';
import 'package:daftariapp/core/services/greeting/greeting_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeDateService implements DateService {
  _FakeDateService(this.current);

  DateTime current;

  @override
  DateTime now() => current;
}

class _SequenceDateService implements DateService {
  _SequenceDateService(this._timestamps);

  final List<DateTime> _timestamps;
  int calls = 0;

  @override
  DateTime now() {
    final index = calls < _timestamps.length ? calls : _timestamps.length - 1;
    calls++;
    return _timestamps[index];
  }
}

void main() {
  group('GreetingService', () {
    test('checks minute before and exact instant of 05:00 boundary', () {
      final clock = _FakeDateService(DateTime(2026, 11, 30, 4, 59));
      final service = GreetingService(clock);

      expect(service.currentPeriod(), GreetingPeriod.evening);
      expect(service.nextBoundary(), DateTime(2026, 11, 30, 5));
      expect(service.durationUntilNextBoundary(), const Duration(minutes: 1));

      clock.current = DateTime(2026, 11, 30, 5, 0);
      expect(service.currentPeriod(), GreetingPeriod.morning);
      expect(service.nextBoundary(), DateTime(2026, 11, 30, 12));
      expect(service.durationUntilNextBoundary(), const Duration(hours: 7));
    });

    test('checks minute before and exact instant of 12:00 boundary', () {
      final clock = _FakeDateService(DateTime(2026, 11, 30, 11, 59));
      final service = GreetingService(clock);

      expect(service.currentPeriod(), GreetingPeriod.morning);
      expect(service.nextBoundary(), DateTime(2026, 11, 30, 12));
      expect(service.durationUntilNextBoundary(), const Duration(minutes: 1));

      clock.current = DateTime(2026, 11, 30, 12, 0);
      expect(service.currentPeriod(), GreetingPeriod.afternoon);
      expect(service.nextBoundary(), DateTime(2026, 11, 30, 18));
      expect(service.durationUntilNextBoundary(), const Duration(hours: 6));
    });

    test('checks minute before and exact instant of 18:00 boundary', () {
      final clock = _FakeDateService(DateTime(2026, 11, 30, 17, 59));
      final service = GreetingService(clock);

      expect(service.currentPeriod(), GreetingPeriod.afternoon);
      expect(service.nextBoundary(), DateTime(2026, 11, 30, 18));
      expect(service.durationUntilNextBoundary(), const Duration(minutes: 1));

      clock.current = DateTime(2026, 11, 30, 18, 0);
      expect(service.currentPeriod(), GreetingPeriod.evening);
      expect(service.nextBoundary(), DateTime(2026, 12, 1, 5));
      expect(service.durationUntilNextBoundary(), const Duration(hours: 11));
    });

    test('schedules evening across midnight and year rollover into 05:00', () {
      final clock = _FakeDateService(DateTime(2026, 12, 31, 23, 30));
      final service = GreetingService(clock);

      expect(service.currentPeriod(), GreetingPeriod.evening);
      expect(service.nextBoundary(), DateTime(2027, 1, 1, 5));
      expect(
        service.durationUntilNextBoundary(),
        const Duration(hours: 5, minutes: 30),
      );

      clock.current = DateTime(2027, 1, 1, 0, 0);
      expect(service.currentPeriod(), GreetingPeriod.evening);
      expect(service.nextBoundary(), DateTime(2027, 1, 1, 5));
      expect(service.durationUntilNextBoundary(), const Duration(hours: 5));
    });

    test(
      'evaluate reads clock once so period and timer cannot straddle noon',
      () {
        final clock = _SequenceDateService([
          DateTime(2026, 11, 30, 11, 59, 59, 999),
          DateTime(2026, 11, 30, 12, 0, 0, 0),
        ]);
        final service = GreetingService(clock);

        final snapshot = service.evaluate();
        expect(clock.calls, 1);
        expect(snapshot.period, GreetingPeriod.morning);
        expect(snapshot.nextBoundary, DateTime(2026, 11, 30, 12));
        expect(
          snapshot.durationUntilNextBoundary,
          const Duration(milliseconds: 1),
        );
      },
    );
  });
}
