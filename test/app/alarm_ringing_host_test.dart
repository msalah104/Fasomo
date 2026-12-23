import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fasomo/app/alarm_ringing_host.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRinging implements RingingAlarms {
  final _opened = StreamController<ScheduledAlarm>.broadcast(sync: true);
  ScheduledAlarm? launchedBy;
  final List<String> ended = [];

  void open(ScheduledAlarm alarm) => _opened.add(alarm);

  @override
  Stream<ScheduledAlarm> get opened => _opened.stream;

  @override
  Future<ScheduledAlarm?> launchAlarm() async => launchedBy;

  @override
  Future<void> stop(ScheduledAlarm alarm) async => ended.add('stop');

  @override
  Future<void> snooze(ScheduledAlarm alarm) async => ended.add('snooze');
}

void main() {
  late _FakeRinging ringing;

  ScheduledAlarm alarmAt(DateTime ringAt) => ScheduledAlarm(
    id: 1,
    kind: AlarmKind.suhoor,
    ringAt: ringAt.toUtc(),
    title: 'title',
    body: 'body',
    stopLabel: 'Stop',
    snoozeLabel: 'Snooze',
    sound: AlarmSound.bell,
  );

  setUp(() => ringing = _FakeRinging());

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, child) =>
            AlarmRingingHost(alarms: ringing, child: child!),
        home: const Text('app'),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('covers the app when an alarm opened it', (tester) async {
    ringing.launchedBy = alarmAt(clock.now());
    await pump(tester);
    expect(find.text('title'), findsOneWidget);

    await tester.tap(find.text('Stop'));
    await tester.pump();
    expect(find.text('title'), findsNothing);
    expect(ringing.ended, ['stop']);
  });

  testWidgets('covers whatever is open, and snoozes', (tester) async {
    await pump(tester);
    expect(find.text('title'), findsNothing);
    ringing.open(alarmAt(clock.now()));
    await tester.pump();
    await tester.tap(find.text('Snooze'));
    await tester.pump();
    expect(find.text('app'), findsOneWidget);
    expect(ringing.ended, ['snooze']);
  });

  testWidgets('closes by itself when the alarm gives up', (tester) async {
    await pump(tester);
    ringing.open(alarmAt(clock.now()));
    await tester.pump();
    await tester.pump(const Duration(minutes: 10, seconds: 1));
    expect(find.text('title'), findsNothing);
    expect(ringing.ended, ['stop']);
  });

  testWidgets('ignores an alarm that ended long ago', (tester) async {
    await pump(tester);
    ringing.open(alarmAt(clock.now().subtract(const Duration(hours: 1))));
    await tester.pump();
    expect(find.text('title'), findsNothing);
  });
}
