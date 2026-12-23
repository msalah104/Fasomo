import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/location/location_repository.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';
import 'package:fasomo/core/notifications/reminder_source.dart';
import 'package:fasomo/core/notifications/reminder_timing.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/prayer_settings.dart';
import 'package:fasomo/core/prayer/prayer_settings_repository.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';

/// The Qiyam wake-up on every night of the horizon, from that night's
/// Maghrib and Fajr at the saved location. Nights the sun doesn't define
/// (polar summer and winter) have none.
class QiyamReminderSource implements ReminderSource {
  const new({
    required this.settings,
    required this.prayerSettings,
    required this.locationRepository,
  });

  final QiyamSettingsRepository settings;
  final PrayerSettingsRepository prayerSettings;
  final LocationRepository locationRepository;

  @override
  Result<List<ReminderOccurrence>, Failure> occurrences({
    required DateTime today,
    required int horizonDays,
  }) {
    final QiyamSettings qiyam;
    switch (settings.getSettings()) {
      case Ok(:final value):
        qiyam = value;
      case Err(:final failure):
        return Err(failure);
    }
    if (!qiyam.enabled) return const Ok([]);

    // Unreadable prayer settings fall back to the defaults, as everywhere.
    final prayer = switch (prayerSettings.getSettings()) {
      Ok(:final value) => value,
      Err() => PrayerSettings.defaults,
    };
    final location = locationRepository.current();
    return Ok([
      for (var offset = 0; offset < horizonDays; offset++)
        if (Night.endingOn(
              CalendarDays.addDays(today, offset),
              prayer,
              location,
            )
            case final night?)
          _occurrence(qiyam, night),
    ]);
  }

  static QiyamOccurrence _occurrence(QiyamSettings qiyam, Night night) {
    final fireAt = qiyam.timeOn(night).toLocal();
    return QiyamOccurrence(
      date: CalendarDays.dateOnly(fireAt),
      timing: ReminderTiming.at(fireAt),
      fajr: night.fajr,
      isLastThird: qiyam.isLastThird,
      style: qiyam.alarm,
    );
  }
}
