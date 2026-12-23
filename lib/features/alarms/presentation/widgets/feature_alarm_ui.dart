import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_badge.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_options.dart';
import 'package:flutter/widgets.dart';

/// The [AlarmUi] the app shell hands to the features that wake the user.
final class FeatureAlarmUi implements AlarmUi {
  const new();

  @override
  Widget badge(AlarmStyle style) => AlarmBadge(style: style);

  @override
  Widget options({
    required AlarmKind kind,
    required AlarmStyle style,
    required ValueChanged<AlarmStyle> onChanged,
  }) => AlarmOptions(kind: kind, style: style, onChanged: onChanged);
}
