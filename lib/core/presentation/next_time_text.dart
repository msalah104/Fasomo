import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/presentation/prayer_text.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';

/// Localized "next at" text. Values become strings only here.
extension NextTimeText on AppLocalizations {
  /// [at] as seen at [now]: "Tonight at 1:14 AM" for something in the coming
  /// night, "Today at …", "Tomorrow at …" or "Mon, Feb 8 at …".
  String nextTime(
    DateTime at, {
    required DateTime now,
    required bool isAtNight,
    required bool use24HourClock,
  }) {
    final local = at.toLocal();
    final time = prayerTime(local, use24HourClock: use24HourClock);
    if (isAtNight && local.difference(now) <= const Duration(days: 1)) {
      return tonightAt(time);
    }
    return switch (CalendarDays.between(now, local)) {
      0 => todayAt(time),
      1 => tomorrowAt(time),
      _ => dayAt(DateFormat.MMMEd(localeName).format(local), time),
    };
  }
}
