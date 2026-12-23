import 'package:clock/clock.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/location/location_repository.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/prayer_settings.dart';
import 'package:fasomo/core/prayer/prayer_settings_repository.dart';
import 'package:fasomo/core/usecases/usecase.dart';

/// The night whose Fajr comes next, then the one after it, at the saved
/// location. Two, because tonight's alarm may already have rung. Empty where
/// there is no night to divide.
class GetUpcomingNights implements UseCase<List<Night>, NoParams> {
  const new({
    required this.prayerSettings,
    required this.locationRepository,
    required this.clock,
  });

  final PrayerSettingsRepository prayerSettings;
  final LocationRepository locationRepository;
  final Clock clock;

  @override
  List<Night> call(NoParams params) {
    final settings = switch (prayerSettings.getSettings()) {
      Ok(:final value) => value,
      Err() => PrayerSettings.defaults,
    };
    final location = locationRepository.current();
    final now = clock.now();
    final today = CalendarDays.dateOnly(now);
    return [
      for (var offset = 0; offset <= 2; offset++)
        if (Night.endingOn(
              CalendarDays.addDays(today, offset),
              settings,
              location,
            )
            case final night? when night.fajr.isAfter(now))
          night,
    ].take(2).toList();
  }
}
