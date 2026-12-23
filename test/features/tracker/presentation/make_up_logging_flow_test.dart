import 'package:clock/clock.dart';
import 'package:fasomo/core/calendar/fasting_calendar.dart';
import 'package:fasomo/core/calendar/hijri_converter.dart';
import 'package:fasomo/core/calendar/hijri_date.dart';
import 'package:fasomo/core/constants/app_constants.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/features/tracker/data/datasources/fast_log_local_data_source.dart';
import 'package:fasomo/features/tracker/data/datasources/qada_reminder_local_data_source.dart';
import 'package:fasomo/features/tracker/data/repositories/fast_log_repository_impl.dart';
import 'package:fasomo/features/tracker/data/repositories/qada_reminder_repository_impl.dart';
import 'package:fasomo/features/tracker/domain/qada_pace_planner.dart';
import 'package:fasomo/features/tracker/domain/usecases/can_make_up_on.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_fast_log_summary.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_qada_pace.dart';
import 'package:fasomo/features/tracker/domain/usecases/get_qada_reminder_settings.dart';
import 'package:fasomo/features/tracker/domain/usecases/save_qada_reminder_settings.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_day_fasted.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_extra_qada_owed.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_make_up_fast.dart';
import 'package:fasomo/features/tracker/domain/usecases/set_ramadan_day_missed.dart';
import 'package:fasomo/features/tracker/presentation/bloc/tracker_bloc.dart';
import 'package:fasomo/features/tracker/presentation/pages/tracker_page.dart';
import 'package:fasomo/features/tracker/presentation/widgets/tracker_day_actions.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Logging make-up fasts through the real widgets, bloc, repository and
/// storage: one fasting day must only ever pay off one day owed.
void main() {
  const calendar = FastingCalendar(UmmAlQuraHijriConverter());
  // Wednesday 28 October 2026, 17 Jumada al-Ula 1448.
  final today = DateTime(2026, 10, 28);
  const todayHijri = HijriDate(1448, 5, 17);
  final yesterday = DateTime(2026, 10, 27);

  late TrackerBloc bloc;

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object> stored = const {},
    Widget page = const TrackerPage(),
    DateTime? now,
  }) async {
    SharedPreferences.setMockInitialValues({
      AppConstants.extraOwedKey: ['1447:5'],
      ...stored,
    });
    final prefs = await SharedPreferences.getInstance();
    final fixed = Clock.fixed((now ?? today).add(const Duration(hours: 14)));
    final log = FastLogRepositoryImpl(
      localDataSource: FastLogLocalDataSourceImpl(sharedPreferences: prefs),
      calendar: calendar,
      clock: fixed,
    );
    final reminders = QadaReminderRepositoryImpl(
      localDataSource: QadaReminderLocalDataSourceImpl(
        sharedPreferences: prefs,
      ),
    );
    bloc = TrackerBloc(
      getSummary: GetFastLogSummary(log),
      setDayFasted: SetDayFasted(log),
      setRamadanDayMissed: SetRamadanDayMissed(log),
      setMakeUpFast: SetMakeUpFast(log),
      setExtraQadaOwed: SetExtraQadaOwed(log),
      canMakeUpOnDay: CanMakeUpOn(log),
      getQadaReminders: GetQadaReminderSettings(reminders),
      saveQadaReminders: SaveQadaReminderSettings(reminders),
      getQadaPace: GetQadaPace(
        planner: const QadaPacePlanner(calendar),
        clock: fixed,
      ),
    )..add(const LoadTracker());
    addTearDown(bloc.close);
    await tester.pumpWidget(
      BlocProvider<TrackerBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: buildAppTheme(Brightness.light),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: page,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Runs [body] with the widgets' ambient clock pinned to [now] as well.
  Future<void> at(DateTime now, Future<void> Function() body) =>
      withClock(Clock.fixed(now.add(const Duration(hours: 14))), body);

  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.text('Log a make-up fast'));
    await tester.pumpAndSettle();
  }

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
  }

  void expectMakeUps(Set<DateTime> days, {required int remaining}) {
    expect(bloc.state.summary.makeUpDays, days);
    expect(bloc.state.summary.qada.madeUp, days.length);
    expect(bloc.state.summary.qada.remaining, remaining);
  }

  testWidgets('logging today lowers the days left by one', (tester) async {
    await at(today, () async {
      await pump(tester);
      expectMakeUps({}, remaining: 5);

      await openPicker(tester);
      await confirm(tester);

      expectMakeUps({today}, remaining: 4);
      expect(find.text('1 of 5 made up'), findsOneWidget);
    });
  });

  testWidgets('logging again without picking a day records nothing more', (
    tester,
  ) async {
    await at(today, () async {
      await pump(tester);
      for (var attempt = 0; attempt < 3; attempt++) {
        await openPicker(tester);
        await confirm(tester);
      }

      expectMakeUps({today}, remaining: 4);
      expect(find.text('1 of 5 made up'), findsOneWidget);
    });
  });

  testWidgets('a day already logged cannot be picked again', (tester) async {
    await at(today, () async {
      await pump(tester);
      await openPicker(tester);
      await confirm(tester);

      await openPicker(tester);
      await tester.tap(find.text('28'));
      await confirm(tester);

      expectMakeUps({today}, remaining: 4);
    });
  });

  testWidgets('a double tap on the button logs the day once', (tester) async {
    await at(today, () async {
      await pump(tester);
      await tester.tap(find.text('Log a make-up fast'));
      await tester.tap(find.text('Log a make-up fast'));
      await tester.pumpAndSettle();
      while (find.text('OK').evaluate().isNotEmpty) {
        await confirm(tester);
      }

      expectMakeUps({today}, remaining: 4);
    });
  });

  testWidgets('two different days lower the days left by two', (tester) async {
    await at(today, () async {
      await pump(tester);
      await openPicker(tester);
      await confirm(tester);
      await openPicker(tester);
      await tester.tap(find.text('27'));
      await confirm(tester);

      expectMakeUps({today, yesterday}, remaining: 3);
    });
  });

  testWidgets('a day already fasted becomes one make-up fast', (tester) async {
    await at(today, () async {
      await pump(
        tester,
        stored: {
          AppConstants.fastLogKey: ['2026-10-28'],
        },
      );
      await openPicker(tester);
      await confirm(tester);

      expectMakeUps({today}, remaining: 4);
      expect(bloc.state.summary.fastedDays, {today});
    });
  });

  testWidgets('no day is suggested when today is not allowed', (tester) async {
    // 1 Shawwal 1447, Eid al-Fitr: the days before it are all in Ramadan.
    final eid = calendar.converter.toGregorian(const HijriDate(1447, 10, 1));
    await at(eid, () async {
      await pump(tester, now: eid);
      await openPicker(tester);
      expect(find.text('Day of the make-up fast'), findsOneWidget);
      await confirm(tester);

      expectMakeUps({}, remaining: 5);
    });
  });

  testWidgets('a double tap on remove leaves the day unmarked', (tester) async {
    await at(today, () async {
      await pump(
        tester,
        stored: {
          AppConstants.fastLogKey: ['2026-10-28'],
          AppConstants.makeUpDaysKey: ['2026-10-28'],
        },
      );
      expectMakeUps({today}, remaining: 4);

      final remove = find.byTooltip('Remove this make-up fast');
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.tap(remove);
      await tester.pumpAndSettle();

      expectMakeUps({}, remaining: 5);
      expect(bloc.state.summary.fastedDays, isEmpty);
    });
  });

  testWidgets('fasted then make-up in the day sheet counts once', (
    tester,
  ) async {
    await at(today, () async {
      await pump(
        tester,
        page: Scaffold(
          body: TrackerDayActions(date: today, hijri: todayHijri),
        ),
      );
      await tester.tap(find.text('I fasted today'));
      await tester.pumpAndSettle();
      expectMakeUps({}, remaining: 5);

      await tester.tap(find.text('Make-up fast'));
      await tester.pumpAndSettle();
      expectMakeUps({today}, remaining: 4);
      expect(bloc.state.summary.fastedDays, {today});
    });
  });
}
