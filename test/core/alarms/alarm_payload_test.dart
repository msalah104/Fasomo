import 'package:fasomo/core/alarms/alarm_payload.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/alarm_style_json.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final alarm = ScheduledAlarm(
    id: 42,
    kind: AlarmKind.qiyam,
    ringAt: DateTime.utc(2027, 2, 9, 1, 14),
    title: 'بدأ الثلث الأخير من الليل',
    body: 'Fajr & more = 4:54 AM, 100%',
    stopLabel: 'إيقاف',
    snoozeLabel: 'Snooze 10 min',
    sound: AlarmSound.softChime,
  );

  test('round-trips every field, Arabic and symbols included', () {
    expect(AlarmPayload.decode(AlarmPayload.encode(alarm)), alarm);
  });

  test('anything else is not an alarm', () {
    for (final payload in [
      null,
      '',
      'reminder/whiteDays/2026-11-02',
      'alarm?',
      'alarm?id=x&kind=qiyam&at=1&sound=bell&origin=schedule',
      'alarm?id=1&kind=nap&at=1&sound=bell&origin=schedule',
    ]) {
      expect(AlarmPayload.decode(payload), isNull, reason: '$payload');
    }
  });

  test('a snooze rings again 10 minutes from now, as another alarm', () {
    final now = DateTime.utc(2027, 2, 9, 1, 16);
    final snoozed = alarm.snoozedAt(now);
    expect(snoozed.ringAt, DateTime.utc(2027, 2, 9, 1, 26));
    expect(snoozed.origin, AlarmOrigin.snooze);
    expect(snoozed.id, isNot(alarm.id));
    expect(snoozed.title, alarm.title);

    final again = snoozed.snoozedAt(snoozed.ringAt);
    expect(again.id, isNot(snoozed.id));
  });

  group('AlarmStyleJson', () {
    test('missing parts have their defaults', () {
      expect(
        AlarmStyleJson.decode(rings: null, sound: null),
        AlarmStyle.defaults,
      );
      expect(
        AlarmStyleJson.decode(rings: false, sound: 'gentle'),
        const AlarmStyle(rings: false, sound: AlarmSound.gentle),
      );
    });

    test('an invalid part makes it unreadable', () {
      expect(AlarmStyleJson.decode(rings: 'yes', sound: null), isNull);
      expect(AlarmStyleJson.decode(rings: true, sound: 'horn'), isNull);
    });
  });
}
