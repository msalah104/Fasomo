import 'package:bloc_test/bloc_test.dart';
import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/presentation/night_bar.dart';
import 'package:fasomo/core/theme/app_theme.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/usecases/get_qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/usecases/save_qiyam_settings.dart';
import 'package:fasomo/features/qiyam/presentation/bloc/qiyam_bloc.dart';
import 'package:fasomo/features/qiyam/presentation/widgets/qiyam_card.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fake_alarm_ui.dart';

class _MockGet extends Mock implements GetQiyamSettings;

class _MockSave extends Mock implements SaveQiyamSettings;

class _MockNights extends Mock implements GetUpcomingNights;

class _MockQiyamBloc extends MockBloc<QiyamEvent, QiyamState>
    implements QiyamBloc;

/// 18:00 to 04:30, so the last third starts at 01:00.
Night _nightBefore(int day) => Night(
  maghrib: DateTime(2027, 2, day - 1, 18).toUtc(),
  fajr: DateTime(2027, 2, day, 4, 30).toUtc(),
);

void main() {
  const on = QiyamSettings(enabled: true);

  setUpAll(() {
    registerFallbackValue(const NoParams());
    registerFallbackValue(QiyamSettings.defaults);
    registerFallbackValue(const QiyamRefreshed());
  });

  group('QiyamBloc', () {
    late _MockGet get;
    late _MockSave save;
    late DateTime now;

    setUp(() {
      get = _MockGet();
      save = _MockSave();
      now = DateTime(2027, 2, 8, 22);
      when(() => get(any())).thenReturn(const Ok(on));
      when(() => save(any())).thenAnswer((_) async => const Ok(null));
    });

    QiyamBloc build() {
      final nights = _MockNights();
      when(
        () => nights(any()),
      ).thenReturn([_nightBefore(9), _nightBefore(10)]);
      return QiyamBloc(
        getSettings: get,
        saveSettings: save,
        getUpcomingNights: nights,
        clock: Clock(() => now),
      );
    }

    test('starts with the saved settings and tonight', () {
      expect(build().state.settings, on);
      expect(build().state.nextAt, DateTime(2027, 2, 9, 1).toUtc());
    });

    test('once tonight has rung, it is the next night', () {
      now = DateTime(2027, 2, 9, 2);
      expect(build().state.nextAt, DateTime(2027, 2, 10, 1).toUtc());
    });

    blocTest<QiyamBloc, QiyamState>(
      'a change shows at once and is saved',
      build: build,
      act: (bloc) =>
          bloc.add(QiyamSettingsChanged(on.withMinutesBeforeFajr(60))),
      expect: () => [
        isA<QiyamState>().having(
          (s) => s.nextAt,
          'nextAt',
          DateTime(2027, 2, 9, 3, 30).toUtc(),
        ),
      ],
      verify: (_) => verify(() => save(any())).called(1),
    );

    blocTest<QiyamBloc, QiyamState>(
      'a change that cannot be saved is undone and reported',
      setUp: () => when(
        () => save(any()),
      ).thenAnswer((_) async => const Err(StorageWriteFailed('x'))),
      build: build,
      act: (bloc) =>
          bloc.add(const QiyamSettingsChanged(QiyamSettings.defaults)),
      skip: 1,
      expect: () => [
        isA<QiyamState>()
            .having((s) => s.settings, 'settings', on)
            .having((s) => s.failure, 'failure', isA<StorageWriteFailed>()),
      ],
    );
  });

  group('the card and its sheet', () {
    late _MockQiyamBloc bloc;

    void given(QiyamSettings settings, {Night? night}) => when(
      () => bloc.state,
    ).thenReturn(QiyamState(settings: settings, night: night));

    setUp(() {
      bloc = _MockQiyamBloc();
      given(on, night: _nightBefore(9));
    });

    Future<void> pump(WidgetTester tester, {String language = 'en'}) async {
      tester.view
        ..physicalSize = const Size(390, 1000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await withClock(
        Clock.fixed(DateTime(2027, 2, 8, 22)),
        () => tester.pumpWidget(
          BlocProvider<QiyamBloc>.value(
            value: bloc,
            child: MaterialApp(
              theme: buildAppTheme(Brightness.dark),
              locale: Locale(language),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: const Scaffold(body: QiyamCard(alarmUi: FakeAlarmUi())),
            ),
          ),
        ),
      );
    }

    void verifyChange(QiyamSettings settings) =>
        verify(() => bloc.add(QiyamSettingsChanged(settings))).called(1);

    testWidgets('says when it wakes the user', (tester) async {
      await pump(tester);
      expect(find.textContaining('Tonight at 1:00'), findsOneWidget);
      expect(find.text('Last third of the night, every night'), findsOneWidget);
      expect(find.text('badge-alarm'), findsOneWidget);
    });

    testWidgets('is a button to a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester);
      expect(
        tester.getSemantics(find.text('Qiyam')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('is Off with no badge until switched on', (tester) async {
      given(QiyamSettings.defaults, night: _nightBefore(9));
      await pump(tester);
      expect(find.text('Off'), findsOneWidget);
      expect(find.text('badge-alarm'), findsNothing);
      await tester.tap(find.byType(Switch));
      verifyChange(on);
    });

    testWidgets('says so where there is no night', (tester) async {
      given(on);
      await pump(tester);
      expect(find.textContaining('No night times'), findsOneWidget);
    });

    testWidgets('the sheet switches to a time before Fajr', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Qiyam'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Rings 1:00'), findsOneWidget);
      final thirds = find.descendant(
        of: find.byType(NightBar),
        matching: find.byWidgetPredicate(
          (w) =>
              w is DecoratedBox &&
              w.decoration is BoxDecoration &&
              w.child == null,
        ),
      );
      expect(thirds, findsNWidgets(3));
      expect(tester.getSize(thirds.first).height, 30);
      expect(find.text('4 h'), findsNothing);
      await tester.tap(find.text('Time before Fajr'));
      verifyChange(on.withMinutesBeforeFajr(60));
      await tester.tap(find.text('options-qiyam'));
      verifyChange(on.copyWith(alarm: const AlarmStyle(rings: false)));
    });

    testWidgets('the sheet offers 30 minutes to 4 hours', (tester) async {
      given(on.withMinutesBeforeFajr(60), night: _nightBefore(9));
      await pump(tester);
      expect(find.text('1 h before Fajr'), findsOneWidget);
      await tester.tap(find.text('Qiyam'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4 h'));
      verifyChange(on.withMinutesBeforeFajr(240));
      await tester.tap(find.text('Start of the last third'));
      verifyChange(on);
    });

    testWidgets('in Arabic the night runs right to left', (tester) async {
      await pump(tester, language: 'ar');
      await tester.tap(find.text('قيام الليل'));
      await tester.pumpAndSettle();
      final maghrib = tester.getCenter(find.textContaining('المغرب 6:00'));
      final fajr = tester.getCenter(find.textContaining('الفجر 4:30'));
      expect(maghrib.dx, greaterThan(fajr.dx));
    });
  });
}
