import 'package:equatable/equatable.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/prayer/night.dart';

/// The suhoor and iftar reminders: whether each is on, how long before Fajr
/// or Maghrib it fires, and whether it also runs on voluntary fasting days.
final class SuhoorIftarSettings extends Equatable {
  const new({
    this.suhoorEnabled = true,
    this.suhoorMinutesBeforeFajr = 45,
    this.suhoorAlarm = AlarmStyle.defaults,
    this.iftarEnabled = true,
    this.iftarMinutesBeforeMaghrib = 0,
    this.onOtherFastingDays = false,
  });

  /// Both on in Ramadan: suhoor 45 minutes before Fajr, iftar at Maghrib.
  static const defaults = SuhoorIftarSettings();

  /// The lead times offered before Fajr.
  static const suhoorOptions = [15, 30, 45, 60, 90, 120, 150, 180];

  /// The lead times offered before Maghrib; 0 is at Maghrib.
  static const iftarOptions = [0, 5, 10, 15];

  final bool suhoorEnabled;

  /// One of [suhoorOptions].
  final int suhoorMinutesBeforeFajr;

  /// How suhoor wakes the user. Iftar is always a plain notification.
  final AlarmStyle suhoorAlarm;
  final bool iftarEnabled;

  /// One of [iftarOptions].
  final int iftarMinutesBeforeMaghrib;

  /// Whether they also fire on every recommended fasting day, not only in
  /// Ramadan.
  final bool onOtherFastingDays;

  bool get anyEnabled => suhoorEnabled || iftarEnabled;

  /// Whether the user wants suhoor to be an alarm.
  bool get wantsAlarm => suhoorEnabled && suhoorAlarm.rings;

  /// When suhoor wakes the user on [night] (UTC).
  DateTime suhoorTimeOn(Night night) =>
      night.fajr.subtract(Duration(minutes: suhoorMinutesBeforeFajr));

  SuhoorIftarSettings copyWith({
    bool? suhoorEnabled,
    int? suhoorMinutesBeforeFajr,
    AlarmStyle? suhoorAlarm,
    bool? iftarEnabled,
    int? iftarMinutesBeforeMaghrib,
    bool? onOtherFastingDays,
  }) => SuhoorIftarSettings(
    suhoorEnabled: suhoorEnabled ?? this.suhoorEnabled,
    suhoorMinutesBeforeFajr:
        suhoorMinutesBeforeFajr ?? this.suhoorMinutesBeforeFajr,
    suhoorAlarm: suhoorAlarm ?? this.suhoorAlarm,
    iftarEnabled: iftarEnabled ?? this.iftarEnabled,
    iftarMinutesBeforeMaghrib:
        iftarMinutesBeforeMaghrib ?? this.iftarMinutesBeforeMaghrib,
    onOtherFastingDays: onOtherFastingDays ?? this.onOtherFastingDays,
  );

  @override
  List<Object> get props => [
    suhoorEnabled,
    suhoorMinutesBeforeFajr,
    suhoorAlarm,
    iftarEnabled,
    iftarMinutesBeforeMaghrib,
    onOtherFastingDays,
  ];
}
