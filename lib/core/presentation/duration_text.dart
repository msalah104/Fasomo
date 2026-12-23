import 'package:fasomo/l10n/generated/app_localizations.dart';

/// Localized lead times. Values become strings only here.
extension DurationText on AppLocalizations {
  /// "45 min", "2 h" or "1 h 30 min".
  String leadTime(int minutes) => switch ((minutes ~/ 60, minutes % 60)) {
    (0, final minutes) => durationMinutes(minutes),
    (final hours, 0) => durationHours(hours),
    (final hours, final minutes) => durationHoursMinutes(
      hours,
      minutes.toString().padLeft(2, '0'),
    ),
  };
}
