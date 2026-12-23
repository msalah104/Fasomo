import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/services/alarms/alarm_kit_gateway.dart';
import 'package:fasomo/native/alarm_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel(AlarmChannel.name);
  const gateway = AlarmKitGateway();
  late List<MethodCall> calls;
  late Object? Function(MethodCall call) answer;

  setUp(() {
    calls = [];
    answer = (_) => null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return answer(call);
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  final alarm = ScheduledAlarm(
    id: 7,
    kind: AlarmKind.suhoor,
    ringAt: DateTime.utc(2027, 2, 9, 2),
    title: 'title',
    body: 'body',
    stopLabel: 'stop',
    snoozeLabel: 'snooze',
    sound: AlarmSound.bell,
  );

  test('every answer maps to a permission', () async {
    for (final (name, permission) in [
      ('authorized', AlarmPermission.allowed),
      ('denied', AlarmPermission.refused),
      ('notDetermined', AlarmPermission.notAllowed),
      ('unsupported', AlarmPermission.unsupported),
    ]) {
      answer = (_) => name;
      final access = await gateway.read();
      expect(access.permission, permission);
      expect(access.showsOnLockScreen, isNull);
    }
  });

  test('asks with the system question first', () async {
    answer = (call) =>
        call.method == 'permission' ? 'notDetermined' : 'authorized';
    expect((await gateway.requestAlarms()).canRing, isTrue);
    expect(calls.last.method, 'requestPermission');
  });

  test('after a refusal it opens Settings instead', () async {
    answer = (call) => call.method == 'permission' ? 'denied' : null;
    await gateway.requestAlarms();
    expect(calls.map((c) => c.method), ['permission', 'openSettings']);
  });

  test('sends the whole alarm, with the bundled sound', () async {
    expect(
      await gateway.schedule(alarm),
      isA<Ok<void, NotificationFailure>>(),
    );
    expect(calls.single.arguments, {
      'id': 7,
      'ringAt': alarm.ringAt.millisecondsSinceEpoch,
      'title': 'title',
      'snoozeLabel': 'snooze',
      'stopLabel': 'stop',
      'snoozeSeconds': 600,
      'origin': 'schedule',
      'sound': 'tone_bell.wav',
    });
    expect(AlarmKitGateway.soundFile(AlarmSound.systemAlarm), isNull);
  });

  test('pending ids come back as a set; none is an empty one', () async {
    answer = (_) => [1, 2];
    expect(
      (await gateway.getPending() as Ok<Set<int>, NotificationFailure>).value,
      {1, 2},
    );
    answer = (_) => null;
    expect(
      (await gateway.getPending() as Ok<Set<int>, NotificationFailure>).value,
      isEmpty,
    );
  });

  test('a platform error is a typed failure', () async {
    answer = (_) => throw PlatformException(code: 'alarmkit');
    expect(
      await gateway.schedule(alarm),
      isA<Err<void, NotificationFailure>>(),
    );
    expect(await gateway.cancel(7), isA<Err<void, NotificationFailure>>());
    expect(
      await gateway.getPending(),
      isA<Err<Set<int>, NotificationFailure>>(),
    );
    expect((await gateway.read()).canRing, isFalse);
  });
}
