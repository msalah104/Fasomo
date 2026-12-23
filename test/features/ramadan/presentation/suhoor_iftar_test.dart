import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/calendar/fasting_calendar.dart';
import 'package:fasomo/core/calendar/hijri_converter.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/ramadan/domain/entities/suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/domain/repositories/suhoor_iftar_settings_repository.dart';
import 'package:fasomo/features/ramadan/domain/suhoor_iftar_reminder_source.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_next_meals.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/domain/usecases/save_suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/suhoor_iftar_bloc.dart';
import 'package:fasomo/features/ramadan/presentation/widgets/suhoor_iftar_reminders.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_alarm_ui.dart';
import '../../../helpers/fake_location_repository.dart';
import '../../../helpers/fake_prayer_settings_repository.dart';

class _MockGet extends Mock implements GetSuhoorIftarSettings;

class _MockSave extends Mock implements SaveSuhoorIftarSettings;

class _MockNights extends Mock implements GetUpcomingNights;

class _MockNextMeals extends Mock implements GetNextMeals;

class _MockSuhoorIftarBloc extends MockBloc<SuhoorIftarEvent, SuhoorIftarState>
    implements SuhoorIftarBloc;

void main() {
  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(SuhoorIftarSettings.defaults);
    registerFallbackValue(
      const SuhoorIftarSettingsChanged(SuhoorIftarSettings.defaults),
    );
  });

  group('SuhoorIftarBloc', () {
    late _MockGet get;
    late _MockSave save;
    late _MockNights nights;
    late _MockNextMeals nextMeals;

    setUp(() {
      get = _MockGet();
      save = _MockSave();
      nights = _MockNights();
      nextMeals = _MockNextMeals();
      when(() => nights(any())).thenReturn(const []);
      when(() => nextMeals(any())).thenReturn(NextMeals.none);
      when(() => get(any())).thenReturn(const Ok(SuhoorIftarSettings.defaults));
      when(() => save(any())).thenAnswer((_) async => const Ok(null));
    });

    SuhoorIftarBloc build() => SuhoorIftarBloc(
      getSettings: get,
      saveSettings: save,
      getUpcomingNights: nights,
      getNextMeals: nextMeals,
    );

    blocTest<SuhoorIftarBloc, SuhoorIftarState>(
      'a reload reads the saved settings again, e.g. after a restore',
      build: build,
      act: (bloc) {
        when(() => get(any())).thenReturn(
          const Ok(SuhoorIftarSettings(iftarMinutesBeforeMaghrib: 5)),
        );
        bloc.add(const SuhoorIftarReloaded());
      },
      expect: () => [
        const SuhoorIftarState(
          settings: SuhoorIftarSettings(iftarMinutesBeforeMaghrib: 5),
        ),
      ],
      verify: (_) => verifyNever(() => save(any())),
    );

    blocTest<SuhoorIftarBloc, SuhoorIftarState>(
      'the next times follow once a change is saved',
      build: build,
      act: (bloc) {
        when(
          () => nextMeals(any()),
        ).thenReturn(NextMeals(suhoor: DateTime(2027, 2, 9, 4)));
        bloc.add(
          const SuhoorIftarSettingsChanged(
            SuhoorIftarSettings(suhoorMinutesBeforeFajr: 60),
          ),
        );
      },
      expect: () => [
        const SuhoorIftarState(
          settings: SuhoorIftarSettings(suhoorMinutesBeforeFajr: 60),
        ),
        SuhoorIftarState(
          settings: const SuhoorIftarSettings(suhoorMinutesBeforeFajr: 60),
          next: NextMeals(suhoor: DateTime(2027, 2, 9, 4)),
        ),
      ],
    );

    test('starts from the saved settings, or the defaults', () {
      when(() => get(any())).thenReturn(
        const Ok(SuhoorIftarSettings(iftarMinutesBeforeMaghrib: 5)),
      );
      expect(build().state.settings.iftarMinutesBeforeMaghrib, 5);

      when(
        () => get(any()),
      ).thenReturn(const Err(StorageReadFailed('ramadan.reminders')));
      expect(build().state.settings, SuhoorIftarSettings.defaults);
    });

    blocTest<SuhoorIftarBloc, SuhoorIftarState>(
      'a change shows at once and is saved',
      build: build,
      act: (bloc) => bloc.add(
        const SuhoorIftarSettingsChanged(
          SuhoorIftarSettings(suhoorMinutesBeforeFajr: 30),
        ),
      ),
      expect: () => [
        const SuhoorIftarState(
          settings: SuhoorIftarSettings(suhoorMinutesBeforeFajr: 30),
        ),
      ],
      verify: (_) => verify(
        () => save(const SuhoorIftarSettings(suhoorMinutesBeforeFajr: 30)),
      ).called(1),
    );

    blocTest<SuhoorIftarBloc, SuhoorIftarState>(
      'a change that cannot be saved is undone and reported',
      build: build,
      setUp: () => when(
        () => save(any()),
      ).thenAnswer((_) async => const Err(StorageWriteFailed('x'))),
      act: (bloc) => bloc.add(
        const SuhoorIftarSettingsChanged(
          SuhoorIftarSettings(iftarEnabled: false),
        ),
      ),
      expect: () => [
        const SuhoorIftarState(
          settings: SuhoorIftarSettings(iftarEnabled: false),
        ),
        const SuhoorIftarState(
          settings: SuhoorIftarSettings.defaults,
          failure: StorageWriteFailed('x'),
        ),
      ],
    );

    blocTest<SuhoorIftarBloc, SuhoorIftarState>(
      'the same settings save nothing',
      build: build,
      act: (bloc) => bloc.add(
        const SuhoorIftarSettingsChanged(SuhoorIftarSettings.defaults),
      ),
      expect: () => <SuhoorIftarState>[],
      verify: (_) => verifyNever(() => save(any())),
    );
  });

  group('the Reminders tab cards and sheets', () {
    late _MockSuhoorIftarBloc bloc;
    final night = Night(
      maghrib: DateTime(2027, 2, 8, 17, 50).toUtc(),
      fajr: DateTime(2027, 2, 9, 5).toUtc(),
    );

    void given(
      SuhoorIftarSettings settings, {
      NextMeals next = NextMeals.none,
    }) => when(() => bloc.state).thenReturn(
      SuhoorIftarState(settings: settings, night: night, next: next),
    );

    setUp(() {
      bloc = _MockSuhoorIftarBloc();
      given(SuhoorIftarSettings.defaults);
    });

    Future<void> pump(WidgetTester tester, {String language = 'en'}) async {
      tester.view
        ..physicalSize = const Size(390, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BlocProvider<SuhoorIftarBloc>.value(
          value: bloc,
          child: MaterialApp(
            theme: buildAppTheme(Brightness.light),
            locale: Locale(language),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: const Scaffold(
              body: SuhoorIftarReminderCards(alarmUi: FakeAlarmUi()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    void verifyChange(SuhoorIftarSettings settings) => verify(
      () => bloc.add(SuhoorIftarSettingsChanged(settings)),
    ).called(1);

    testWidgets('say when each comes next', (tester) async {
      await withClock(Clock.fixed(DateTime(2027, 2, 8, 12)), () async {
        given(
          SuhoorIftarSettings.defaults,
          next: NextMeals(
            suhoor: DateTime(2027, 2, 9, 4, 15),
            iftar: DateTime(2027, 2, 8, 17, 50),
          ),
        );
        await pump(tester);
      });
      expect(find.textContaining('Tonight at 4:15'), findsOneWidget);
      expect(find.text('45 min before Fajr'), findsOneWidget);
      expect(find.text('badge-alarm'), findsOneWidget);
      expect(find.textContaining('Today at 5:50'), findsOneWidget);
      expect(find.text('At Maghrib'), findsOneWidget);
      expect(find.text('badge-notification'), findsOneWidget);
    });

    testWidgets('say that they start with Ramadan, or are off', (tester) async {
      given(const SuhoorIftarSettings(iftarEnabled: false));
      await pump(tester);
      expect(find.text('Starts with Ramadan'), findsOneWidget);
      expect(find.text('Off'), findsOneWidget);
    });

    testWidgets('the switches turn each one off', (tester) async {
      await pump(tester);
      await tester.tap(find.byType(Switch).first);
      verifyChange(const SuhoorIftarSettings(suhoorEnabled: false));
      await tester.tap(find.byType(Switch).last);
      verifyChange(const SuhoorIftarSettings(iftarEnabled: false));
    });

    testWidgets('the suhoor sheet offers up to 3 hours', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Suhoor'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Rings 4:15'), findsOneWidget);
      await tester.tap(find.text('3 h'));
      verifyChange(const SuhoorIftarSettings(suhoorMinutesBeforeFajr: 180));
      await tester.tap(find.text('1 h 30 min'));
      verifyChange(const SuhoorIftarSettings(suhoorMinutesBeforeFajr: 90));
      await tester.tap(find.text('Also on other fasting days'));
      verifyChange(const SuhoorIftarSettings(onOtherFastingDays: true));
      await tester.tap(find.text('options-suhoor'));
      verifyChange(
        const SuhoorIftarSettings(suhoorAlarm: AlarmStyle(rings: false)),
      );
    });

    testWidgets('the iftar sheet changes its lead time', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Iftar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('5 min before Maghrib'));
      verifyChange(const SuhoorIftarSettings(iftarMinutesBeforeMaghrib: 5));
    });

    testWidgets('report a change that could not be saved', (tester) async {
      whenListen(
        bloc,
        Stream.value(
          const SuhoorIftarState(
            settings: SuhoorIftarSettings.defaults,
            failure: StorageWriteFailed('x'),
          ),
        ),
        initialState: const SuhoorIftarState(
          settings: SuhoorIftarSettings.defaults,
        ),
      );
      await pump(tester);
      expect(find.textContaining('Could not save this setting'), findsOne);
    });

    testWidgets('in Arabic, right to left', (tester) async {
      await pump(tester, language: 'ar');
      expect(find.text('قبل الفجر بـ45 د'), findsOneWidget);
      expect(
        Directionality.of(tester.element(find.text('السحور'))),
        TextDirection.rtl,
      );
      await tester.tap(find.text('السحور'));
      await tester.pumpAndSettle();
      expect(find.text('في أيام الصيام الأخرى أيضًا'), findsOneWidget);
    });
  });

  group('GetNextMeals', () {
    test('is the first of each still to come', () {
      final next = _nextMealsAt(DateTime(2027, 2, 10, 12));
      expect(next.iftar!.isAfter(DateTime(2027, 2, 10, 12)), isTrue);
      expect(next.suhoor!.isAfter(DateTime(2027, 2, 10, 12)), isTrue);
      expect(
        next.suhoor!.difference(DateTime(2027, 2, 10, 12)).inHours,
        lessThan(36),
      );
    });

    test('is nothing with Ramadan far away', () {
      expect(_nextMealsAt(DateTime(2026, 6)), NextMeals.none);
    });
  });
}

NextMeals _nextMealsAt(DateTime now) {
  final get = _MockGetRepository();
  when(
    get.getSettings,
  ).thenReturn(const Ok(SuhoorIftarSettings.defaults));
  return GetNextMeals(
    source: SuhoorIftarReminderSource(
      settings: get,
      prayerSettings: FakePrayerSettingsRepository(),
      locationRepository: FakeLocationRepository(GeoPoint.makkah),
      calendar: const FastingCalendar(UmmAlQuraHijriConverter()),
    ),
    clock: Clock.fixed(now),
  )(const NoParams());
}

class _MockGetRepository extends Mock implements SuhoorIftarSettingsRepository;
