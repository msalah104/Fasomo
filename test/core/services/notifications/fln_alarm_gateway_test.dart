// Tests the adapter itself, so it sees the plugin.
import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_payload.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/services/notifications/fln_notification_gateway.dart';
import 'package:fasomo/native/alarm_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:timezone/timezone.dart' as tz;

class _MockPlugin extends Mock implements FlutterLocalNotificationsPlugin;

class _MockAndroid extends Mock
    implements AndroidFlutterLocalNotificationsPlugin;

class _MockChannel extends Mock implements AlarmChannel;

void main() {
  final now = DateTime.utc(2027, 2, 9, 1, 15);
  late _MockPlugin plugin;
  late _MockAndroid android;
  late _MockChannel channel;
  late FlnAlarmGateway gateway;

  final alarm = ScheduledAlarm(
    id: 7,
    kind: AlarmKind.qiyam,
    ringAt: DateTime.utc(2027, 2, 9, 1, 14),
    title: 'title',
    body: 'body',
    stopLabel: 'stop',
    snoozeLabel: 'snooze',
    sound: AlarmSound.bell,
  );

  setUpAll(() {
    registerFallbackValue(tz.TZDateTime.utc(2027));
    registerFallbackValue(const NotificationDetails());
    registerFallbackValue(AndroidScheduleMode.alarmClock);
  });

  setUp(() {
    plugin = _MockPlugin();
    android = _MockAndroid();
    channel = _MockChannel();
    gateway = FlnAlarmGateway(
      plugin,
      channel: channel,
      clock: Clock.fixed(now),
    );
    when(
      () => plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >(),
    ).thenReturn(android);
    when(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        payload: any(named: 'payload'),
        scheduledDate: any(named: 'scheduledDate'),
        notificationDetails: any(named: 'notificationDetails'),
        androidScheduleMode: any(named: 'androidScheduleMode'),
      ),
    ).thenAnswer((_) async {});
    when(() => plugin.cancel(id: any(named: 'id'))).thenAnswer((_) async {});
    when(() => channel.endRinging()).thenAnswer((_) async {});
  });

  /// What was set, picked by type: mocktail doesn't promise the order in
  /// which it captures named arguments.
  ({
    ScheduledAlarm alarm,
    tz.TZDateTime date,
    AndroidNotificationDetails details,
    AndroidScheduleMode mode,
  })
  scheduled() {
    final captured = verify(
      () => plugin.zonedSchedule(
        id: any(named: 'id'),
        title: any(named: 'title'),
        body: any(named: 'body'),
        payload: captureAny(named: 'payload'),
        scheduledDate: captureAny(named: 'scheduledDate'),
        notificationDetails: captureAny(named: 'notificationDetails'),
        androidScheduleMode: captureAny(named: 'androidScheduleMode'),
      ),
    ).captured;
    return (
      alarm: AlarmPayload.decode(captured.whereType<String>().single)!,
      date: captured.whereType<tz.TZDateTime>().single,
      details: captured.whereType<NotificationDetails>().single.android!,
      mode: captured.whereType<AndroidScheduleMode>().single,
    );
  }

  test('rings on the alarm volume until it is stopped', () async {
    await gateway.schedule(alarm);
    final set = scheduled();

    expect(set.alarm, alarm);
    expect(set.date.isAtSameMomentAs(alarm.ringAt), isTrue);
    expect(set.mode, AndroidScheduleMode.alarmClock);
    final shown = set.details;
    expect(shown.audioAttributesUsage, AudioAttributesUsage.alarm);
    expect(shown.category, AndroidNotificationCategory.alarm);
    expect(shown.additionalFlags, [4]);
    expect(shown.fullScreenIntent, isTrue);
    expect(shown.autoCancel, isFalse);
    expect(shown.actions!.map((a) => a.title), ['stop', 'snooze']);
    expect(
      (shown.sound! as RawResourceAndroidNotificationSound).sound,
      'tone_bell',
    );
  });

  test('each sound has its own channel', () async {
    final ids = <String>{};
    for (final sound in AlarmSound.values) {
      await gateway.schedule(
        ScheduledAlarm(
          id: 1,
          kind: AlarmKind.qiyam,
          ringAt: alarm.ringAt,
          title: '',
          body: '',
          stopLabel: '',
          snoozeLabel: '',
          sound: sound,
        ),
      );
      ids.add(scheduled().details.channelId);
    }
    expect(ids, hasLength(AlarmSound.values.length));
  });

  test('alarms and notifications each see only their own', () async {
    PendingNotificationRequest request(int id, String payload) =>
        PendingNotificationRequest(id, null, null, payload);
    when(() => plugin.pendingNotificationRequests()).thenAnswer(
      (_) async => [
        request(1, 'reminder/whiteDays/2026-11-02'),
        request(7, AlarmPayload.encode(alarm)),
        request(8, AlarmPayload.encode(alarm.snoozedAt(now))),
        request(9, AlarmPayload.encode(alarm.asTrialAt(now))),
      ],
    );
    expect(
      (await gateway.getPending() as Ok<Set<int>, NotificationFailure>).value,
      {7},
    );
    expect(
      (await FlnNotificationGateway(plugin).getPending()
              as Ok<Set<int>, NotificationFailure>)
          .value,
      {1},
    );
  });

  test('a snooze sets the next one, then stops this one', () async {
    await gateway.snooze(alarm);
    expect(
      scheduled().alarm.ringAt,
      now.add(const Duration(minutes: 10)),
    );
    verify(() => plugin.cancel(id: 7)).called(1);
    verify(() => channel.endRinging()).called(1);
  });

  group('access', () {
    void given({
      required bool notifications,
      required bool exact,
      required bool lockScreen,
    }) {
      when(
        () => android.areNotificationsEnabled(),
      ).thenAnswer((_) async => notifications);
      when(
        () => android.canScheduleExactNotifications(),
      ).thenAnswer((_) async => exact);
      when(
        () => channel.canUseFullScreenIntent(),
      ).thenAnswer((_) async => lockScreen);
    }

    test('needs notifications and exact alarms', () async {
      given(notifications: true, exact: true, lockScreen: false);
      final access = await gateway.read();
      expect(access.canRing, isTrue);
      expect(access.isComplete, isFalse);

      given(notifications: false, exact: true, lockScreen: true);
      expect((await gateway.read()).canRing, isFalse);
      given(notifications: true, exact: false, lockScreen: true);
      expect((await gateway.read()).canRing, isFalse);
    });

    test('a platform error means it cannot ring', () async {
      when(
        () => android.areNotificationsEnabled(),
      ).thenThrow(PlatformException(code: 'x'));
      expect((await gateway.read()).canRing, isFalse);
    });
  });

  group('launchAlarm', () {
    void launchedBy(String payload, {required bool isRinging}) {
      when(() => plugin.getNotificationAppLaunchDetails()).thenAnswer(
        (_) async => NotificationAppLaunchDetails(
          true,
          notificationResponse: NotificationResponse(
            notificationResponseType:
                NotificationResponseType.selectedNotification,
            payload: payload,
          ),
        ),
      );
      when(() => android.getActiveNotifications()).thenAnswer(
        (_) async => [if (isRinging) ActiveNotification(id: alarm.id)],
      );
    }

    test('is the alarm that opened the app', () async {
      launchedBy(AlarmPayload.encode(alarm), isRinging: true);
      expect(await gateway.launchAlarm(), alarm);
    });

    test('is nothing once that alarm has ended', () async {
      launchedBy(AlarmPayload.encode(alarm), isRinging: false);
      expect(await gateway.launchAlarm(), isNull);
      verify(() => channel.endRinging()).called(1);
    });

    test('is nothing for a reminder', () async {
      launchedBy('reminder/whiteDays/2026-11-02', isRinging: true);
      expect(await gateway.launchAlarm(), isNull);
    });
  });

  test('opening an alarm while the app runs is reported', () async {
    final opened = expectLater(gateway.opened, emits(alarm));
    gateway
      ..onResponse(
        const NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: 'reminder/whiteDays/2026-11-02',
        ),
      )
      ..onResponse(
        NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotification,
          payload: AlarmPayload.encode(alarm),
        ),
      );
    await opened;
  });
}
