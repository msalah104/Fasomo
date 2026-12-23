import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/alarms/try_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/features/alarms/presentation/pages/alarm_ringing_page.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_badge.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_options.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_alarm_gateway.dart';

void main() {
  final now = DateTime(2027, 2, 8, 22);
  const allowed = AlarmAccess(
    permission: AlarmPermission.allowed,
    showsOnLockScreen: true,
  );
  late FakeAlarmGateway alarms;
  late List<AlarmStyle> changes;

  setUp(() {
    alarms = FakeAlarmGateway();
    changes = [];
  });

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    String language = 'en',
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AlarmAccessBloc(
          gateway: alarms,
          tryAlarm: TryAlarm(gateway: alarms, clock: Clock.fixed(now)),
        )..add(const AlarmAccessRefreshed()),
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          locale: Locale(language),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: Scaffold(body: child),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Widget options([AlarmStyle style = AlarmStyle.defaults]) =>
      SingleChildScrollView(
        child: AlarmOptions(
          kind: AlarmKind.qiyam,
          style: style,
          onChanged: changes.add,
        ),
      );

  testWidgets('the badge says what the user will really get', (tester) async {
    await pump(tester, const AlarmBadge(style: AlarmStyle.defaults));
    expect(find.text('Notification'), findsOneWidget);

    alarms.access = allowed;
    await tester.pumpWidget(const SizedBox());
    await pump(tester, const AlarmBadge(style: AlarmStyle.defaults));
    expect(find.text('Alarm'), findsOneWidget);
  });

  testWidgets('allowed: the sound can change and it can be tried', (
    tester,
  ) async {
    alarms.access = allowed;
    await pump(tester, options());

    await tester.tap(find.text('Alarm sound'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bell'));
    await tester.pumpAndSettle();
    expect(changes, [const AlarmStyle(sound: AlarmSound.bell)]);

    await tester.tap(find.text('Try the alarm'));
    await tester.pumpAndSettle();
    final trial = alarms.pending.values.single;
    expect(trial.origin, AlarmOrigin.trial);
    expect(trial.ringAt, now.add(const Duration(seconds: 10)).toUtc());
    expect(find.textContaining('It rings in 10 seconds'), findsOneWidget);
  });

  testWidgets('a trial that cannot be set says so', (tester) async {
    alarms.access = allowed;
    await pump(tester, options());
    alarms.failWith = const NotificationPlatformFailed('schedule');
    await tester.tap(find.text('Try the alarm'));
    await tester.pumpAndSettle();
    expect(find.text('Could not set the alarm.'), findsOneWidget);
  });

  testWidgets('not allowed: says so and explains both permissions', (
    tester,
  ) async {
    alarms.grants = const AlarmAccess(
      permission: AlarmPermission.allowed,
      showsOnLockScreen: false,
    );
    await pump(tester, options());
    expect(find.textContaining("doesn't let Fasomo ring"), findsOneWidget);
    expect(find.text('Try the alarm'), findsNothing);

    await tester.tap(find.text('Allow alarms'));
    await tester.pumpAndSettle();
    expect(find.text('Let Fasomo wake you'), findsOneWidget);
    expect(find.text('Allow'), findsNWidgets(2));

    await tester.tap(find.text('Allow').first);
    await tester.pumpAndSettle();
    expect(find.text('Allowed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(changes, isEmpty);
    expect(find.textContaining("can't show on the lock screen"), findsOne);
  });

  testWidgets('"Use notifications instead" is kept as the choice', (
    tester,
  ) async {
    await pump(tester, options());
    await tester.tap(find.text('Allow alarms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use notifications instead'));
    await tester.pumpAndSettle();
    expect(changes, [const AlarmStyle(rings: false)]);
  });

  testWidgets('iPhone asks with the system question, not a sheet', (
    tester,
  ) async {
    alarms
      ..access = const AlarmAccess(permission: AlarmPermission.notAllowed)
      ..grants = const AlarmAccess(permission: AlarmPermission.allowed);
    await pump(tester, options());
    await tester.tap(find.text('Allow alarms'));
    await tester.pumpAndSettle();
    expect(find.text('Let Fasomo wake you'), findsNothing);
    expect(find.text('Try the alarm'), findsOneWidget);
  });

  testWidgets('an iPhone that can never ring says what comes instead', (
    tester,
  ) async {
    alarms.access = AlarmAccess.unsupported;
    await pump(tester, options());
    expect(find.textContaining('only from iOS 26'), findsOneWidget);
    expect(find.text('Allow alarms'), findsNothing);
    expect(find.text('Try the alarm'), findsNothing);
  });

  group('the ringing screen', () {
    final alarm = ScheduledAlarm(
      id: 1,
      kind: AlarmKind.qiyam,
      ringAt: DateTime(2027, 2, 9, 1, 14).toUtc(),
      title: 'The last third of the night has begun',
      body: 'Fajr is at 4:54 AM.',
      stopLabel: 'Stop',
      snoozeLabel: 'Snooze 10 min',
      sound: AlarmSound.bell,
    );

    for (final scale in [1.0, 2.0]) {
      testWidgets('shows the time and both buttons at ${scale}x text', (
        tester,
      ) async {
        final pressed = <String>[];
        await pump(
          tester,
          AlarmRingingPage(
            alarm: alarm,
            onStop: () => pressed.add('stop'),
            onSnooze: () => pressed.add('snooze'),
          ),
          textScale: scale,
        );
        expect(find.textContaining('1:14'), findsOneWidget);
        expect(find.text('Qiyam'), findsOneWidget);
        expect(find.text(alarm.title), findsOneWidget);
        for (final label in ['Snooze 10 min', 'Stop']) {
          await tester.ensureVisible(find.text(label));
          await tester.tap(find.text(label));
        }
        expect(pressed, ['snooze', 'stop']);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      });
    }
  });
}
