import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:flutter/material.dart';

/// Plain stand-ins for the alarms feature's widgets.
class FakeAlarmUi implements AlarmUi {
  const new();

  @override
  Widget badge(AlarmStyle style) =>
      Text(style.rings ? 'badge-alarm' : 'badge-notification');

  @override
  Widget options({
    required AlarmKind kind,
    required AlarmStyle style,
    required ValueChanged<AlarmStyle> onChanged,
  }) => TextButton(
    onPressed: () => onChanged(style.copyWith(rings: !style.rings)),
    child: Text('options-${kind.name}'),
  );
}
