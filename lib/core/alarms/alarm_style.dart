import 'package:equatable/equatable.dart';
import 'package:fasomo/core/notifications/notification_tone.dart';

/// The sound an alarm repeats until it is stopped.
enum AlarmSound {
  /// The device's own alarm sound.
  systemAlarm,

  /// The bundled tones; see `tool/tones/generate_tones.py`.
  softChime,
  bell,
  gentle;

  /// The bundled tone it repeats, or `null` for the device's own sound.
  NotificationTone? get tone => switch (this) {
    AlarmSound.systemAlarm => null,
    AlarmSound.softChime => NotificationTone.softChime,
    AlarmSound.bell => NotificationTone.bell,
    AlarmSound.gentle => NotificationTone.gentle,
  };

  /// The sound stored as [name], or `null` for an unknown one.
  static AlarmSound? byName(Object? name) =>
      values.where((sound) => sound.name == name).firstOrNull;
}

/// How a wake-up reminder reaches the user.
final class AlarmStyle extends Equatable {
  const new({this.rings = true, this.sound = AlarmSound.systemAlarm});

  /// Rings until it is stopped, with the device's own alarm sound.
  static const defaults = AlarmStyle();

  /// `true` to ring until stopped, `false` for a normal notification. An
  /// alarm the phone doesn't allow is sent as a notification.
  final bool rings;
  final AlarmSound sound;

  AlarmStyle copyWith({bool? rings, AlarmSound? sound}) =>
      AlarmStyle(rings: rings ?? this.rings, sound: sound ?? this.sound);

  @override
  List<Object> get props => [rings, sound];
}
