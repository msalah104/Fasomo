import 'package:equatable/equatable.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/prayer/night.dart';

/// The Qiyam wake-up: every night of the year, at the start of the last
/// third of the night or a set time before Fajr.
final class QiyamSettings extends Equatable {
  const new({
    this.enabled = false,
    this.minutesBeforeFajr,
    this.alarm = AlarmStyle.defaults,
  });

  /// Off until the user asks to be woken every night.
  static const defaults = QiyamSettings();

  /// The lead times offered before Fajr.
  static const options = [30, 60, 90, 120, 180, 240];

  /// The lead time a switch away from the last third starts at.
  static const defaultMinutes = 60;

  final bool enabled;

  /// One of [options], or `null` for the start of the last third.
  final int? minutesBeforeFajr;
  final AlarmStyle alarm;

  bool get isLastThird => minutesBeforeFajr == null;

  /// Whether the user wants to be woken by an alarm.
  bool get wantsAlarm => enabled && alarm.rings;

  /// When it wakes the user on [night] (UTC).
  DateTime timeOn(Night night) => switch (minutesBeforeFajr) {
    final minutes? => night.beforeFajr(minutes),
    null => night.lastThird,
  };

  /// These settings at [minutes] before Fajr; `null` is the last third.
  QiyamSettings withMinutesBeforeFajr(int? minutes) => QiyamSettings(
    enabled: enabled,
    minutesBeforeFajr: minutes,
    alarm: alarm,
  );

  QiyamSettings copyWith({bool? enabled, AlarmStyle? alarm}) => QiyamSettings(
    enabled: enabled ?? this.enabled,
    minutesBeforeFajr: minutesBeforeFajr,
    alarm: alarm ?? this.alarm,
  );

  @override
  List<Object?> get props => [enabled, minutesBeforeFajr, alarm];
}
