import 'package:fasomo/core/alarms/alarm_style.dart';

/// Reads a stored [AlarmStyle].
abstract final class AlarmStyleJson {
  /// The style, with the default for a missing part, or `null` when a part
  /// is there but isn't valid.
  static AlarmStyle? decode({required Object? rings, required Object? sound}) {
    final decodedSound = sound == null
        ? AlarmStyle.defaults.sound
        : AlarmSound.byName(sound);
    if (rings is! bool? || decodedSound == null) return null;
    return AlarmStyle(
      rings: rings ?? AlarmStyle.defaults.rings,
      sound: decodedSound,
    );
  }
}
