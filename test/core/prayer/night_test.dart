import 'package:clock/clock.dart';
import 'package:fasomo/core/location/city_catalog.dart';
import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/prayer_settings.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_location_repository.dart';
import '../../helpers/fake_prayer_settings_repository.dart';

void main() {
  final cairo = GeoPoint.fromCity(CityCatalog.byId('EG:Cairo')!);

  group('Night', () {
    test('the last third starts two thirds after Maghrib', () {
      // 18:00 to 04:30 is 10 h 30 min, so each third is 3 h 30 min.
      final night = Night(
        maghrib: DateTime.utc(2027, 2, 8, 18),
        fajr: DateTime.utc(2027, 2, 9, 4, 30),
      );
      expect(night.lastThird, DateTime.utc(2027, 2, 9, 1));
    });

    test('the last third is rounded up to the minute', () {
      final night = Night(
        maghrib: DateTime.utc(2027, 2, 8, 18),
        fajr: DateTime.utc(2027, 2, 9, 4, 31),
      );
      // Exactly 01:00:40.
      expect(night.lastThird, DateTime.utc(2027, 2, 9, 1, 1));
    });

    test('a time before Fajr never falls before Maghrib', () {
      final short = Night(
        maghrib: DateTime.utc(2027, 6, 20, 21),
        fajr: DateTime.utc(2027, 6, 21),
      );
      expect(short.beforeFajr(60), DateTime.utc(2027, 6, 20, 23));
      expect(short.beforeFajr(240), short.maghrib);
    });

    test('runs from the evening before to the Fajr of its date', () {
      const settings = PrayerSettings.defaults;
      final date = DateTime(2027, 2, 9);
      final night = Night.endingOn(date, settings, cairo)!;
      expect(night.fajr, settings.timesOn(date, cairo, inRamadan: true).fajr);
      expect(
        night.maghrib,
        settings.timesOn(DateTime(2027, 2, 8), cairo, inRamadan: true).maghrib,
      );
    });

    test('there is none in the polar summer', () {
      const longyearbyen = GeoPoint(
        latitude: 78.2,
        longitude: 15.6,
        source: LocationSource.device,
      );
      expect(
        Night.endingOn(
          DateTime(2027, 6, 21),
          PrayerSettings.defaults,
          longyearbyen,
        ),
        isNull,
      );
    });
  });

  group('GetUpcomingNights', () {
    List<Night> at(DateTime now) => GetUpcomingNights(
      prayerSettings: FakePrayerSettingsRepository(),
      locationRepository: FakeLocationRepository(cairo),
      clock: Clock.fixed(now),
    )(const NoParams());

    final tonight = Night.endingOn(
      DateTime(2027, 2, 9),
      PrayerSettings.defaults,
      cairo,
    )!;

    test('starts with the night whose Fajr comes next', () {
      final before = at(tonight.fajr.subtract(const Duration(minutes: 1)));
      expect(before.first, tonight);
      expect(before, hasLength(2));

      final after = at(tonight.fajr.add(const Duration(minutes: 1)));
      expect(after.first.fajr.isAfter(tonight.fajr), isTrue);
    });
  });
}
