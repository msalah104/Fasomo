import 'package:equatable/equatable.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/prayer/prayer_settings.dart';

/// One night, from Maghrib to the Fajr that ends it (both UTC).
final class Night extends Equatable {
  const new({required this.maghrib, required this.fajr});

  final DateTime maghrib;
  final DateTime fajr;

  /// The night that ends with the Fajr of the local day [date], or `null`
  /// where the sun doesn't rise or set, so there is no night to divide.
  static Night? endingOn(
    DateTime date,
    PrayerSettings settings,
    GeoPoint location,
  ) {
    // Ramadan only moves Isha, which a night doesn't use.
    final maghrib = settings
        .timesOn(CalendarDays.addDays(date, -1), location, inRamadan: false)
        .maghrib;
    final fajr = settings.timesOn(date, location, inRamadan: false).fajr;
    if (maghrib == null || fajr == null || !fajr.isAfter(maghrib)) return null;
    return Night(maghrib: maghrib, fajr: fajr);
  }

  Duration get length => fajr.difference(maghrib);

  /// When the last third begins, to the minute. Rounded up, so it never
  /// falls just before the third has begun.
  DateTime get lastThird {
    const minute = Duration.millisecondsPerMinute;
    final start = fajr.subtract(length ~/ 3).millisecondsSinceEpoch;
    return DateTime.fromMillisecondsSinceEpoch(
      (start / minute).ceil() * minute,
      isUtc: true,
    );
  }

  /// [minutes] before Fajr, but never before the night has begun.
  DateTime beforeFajr(int minutes) {
    final time = fajr.subtract(Duration(minutes: minutes));
    return time.isBefore(maghrib) ? maghrib : time;
  }

  @override
  List<Object> get props => [maghrib, fajr];
}
