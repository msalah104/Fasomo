import 'package:fasomo/core/alarms/alarm_planner.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';
import 'package:fasomo/core/notifications/reminder_timing.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_copy.dart';

void main() {
  final now = DateTime(2027, 2, 8, 12);
  final horizonEnd = DateTime(2027, 4, 9);

  QiyamOccurrence qiyam(DateTime at, {AlarmSound sound = AlarmSound.bell}) =>
      QiyamOccurrence(
        date: DateTime(at.year, at.month, at.day),
        timing: ReminderTiming.at(at),
        fajr: DateTime.utc(at.year, at.month, at.day, 5),
        isLastThird: true,
        style: AlarmStyle(sound: sound),
      );

  SuhoorIftarOccurrence meal(
    DateTime at, {
    FastingMeal meal = FastingMeal.suhoor,
    AlarmStyle? alarm = AlarmStyle.defaults,
  }) => SuhoorIftarOccurrence(
    date: DateTime(at.year, at.month, at.day),
    timing: ReminderTiming.at(at),
    meal: meal,
    prayerTime: DateTime.utc(at.year, at.month, at.day, 5),
    minutesBefore: 45,
    alarm: alarm,
  );

  AlarmPlan plan(List<ReminderOccurrence> occurrences) => AlarmPlanner.plan(
    occurrences,
    copy: const TestCopy(),
    now: now,
    horizonEnd: horizonEnd,
  );

  test('only Qiyam and suhoor set to ring, and only those to come', () {
    final result = plan([
      qiyam(DateTime(2027, 2, 8, 2)),
      qiyam(DateTime(2027, 2, 9, 2)),
      meal(DateTime(2027, 2, 9, 4)),
      meal(DateTime(2027, 2, 10, 4), alarm: const AlarmStyle(rings: false)),
      meal(DateTime(2027, 2, 9, 18), meal: FastingMeal.iftar, alarm: null),
    ]);
    expect(result.requests.map((r) => (r.kind, r.ringAt)), [
      (AlarmKind.qiyam, DateTime(2027, 2, 9, 2)),
      (AlarmKind.suhoor, DateTime(2027, 2, 9, 4)),
    ]);
  });

  test('within 15 minutes they ring once, at the earlier time', () {
    final result = plan([
      meal(DateTime(2027, 2, 9, 4, 15)),
      qiyam(DateTime(2027, 2, 9, 4)),
    ]);
    final request = result.requests.single;
    expect(request.kind, AlarmKind.qiyamAndSuhoor);
    expect(request.ringAt, DateTime(2027, 2, 9, 4));
    expect(request.title, 'qiyam+suhoor');
    expect(request.sound, AlarmSound.bell);
  });

  test('16 minutes apart they ring twice', () {
    final result = plan([
      qiyam(DateTime(2027, 2, 9, 4)),
      meal(DateTime(2027, 2, 9, 4, 16)),
    ]);
    expect(result.requests, hasLength(2));
  });

  test('sets 14 days and says when they end', () {
    final result = plan([
      for (var day = 9; day < 40; day++) ...[
        qiyam(DateTime(2027, 2, day, 2)),
        meal(DateTime(2027, 2, day, 4)),
      ],
    ]);
    expect(result.requests, hasLength(28));
    expect(result.endsAt, DateTime(2027, 2, 22, 4));
  });

  test('alarms that end by themselves are not cut short', () {
    // The last days of Ramadan.
    final result = plan([
      for (var day = 9; day < 12; day++) meal(DateTime(2027, 2, day, 4)),
    ]);
    expect(result.requests, hasLength(3));
    expect(result.endsAt, isNull);
  });

  test('alarms that reach the horizon may have more after it', () {
    final result = plan([meal(DateTime(2027, 4, 8, 4))]);
    expect(result.endsAt, DateTime(2027, 4, 8, 4));
  });

  test('the id is stable, and changes with the time, text or sound', () {
    ScheduledAlarm alarm(QiyamOccurrence occurrence) => AlarmPlanner.toAlarm(
      plan([occurrence]).requests.single,
      const TestCopy(),
    );
    final base = alarm(qiyam(DateTime(2027, 2, 9, 2)));
    expect(alarm(qiyam(DateTime(2027, 2, 9, 2))), base);
    expect(alarm(qiyam(DateTime(2027, 2, 9, 2, 1))).id, isNot(base.id));
    expect(
      alarm(qiyam(DateTime(2027, 2, 9, 2), sound: AlarmSound.gentle)).id,
      isNot(base.id),
    );
    expect(base.ringAt, DateTime(2027, 2, 9, 2).toUtc());
    expect(base.snoozeLabel, 'snooze-10');
  });
}
