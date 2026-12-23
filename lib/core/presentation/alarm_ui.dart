import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:flutter/widgets.dart';

/// The alarm parts of a wake-up's card and sheet. The alarms feature builds
/// them and the app shell hands them to the features that wake the user, so
/// those features don't depend on it.
abstract interface class AlarmUi {
  /// "Alarm" or "Notification": what [style] really is on this phone now.
  Widget badge(AlarmStyle style);

  /// The choices for [style], and what the phone still has to allow.
  Widget options({
    required AlarmKind kind,
    required AlarmStyle style,
    required ValueChanged<AlarmStyle> onChanged,
  });
}
