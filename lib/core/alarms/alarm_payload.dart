import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';

/// A [ScheduledAlarm] as the text the OS keeps with it, e.g.
/// `alarm?id=12&kind=qiyam&at=1798002000000&…`. It holds the whole alarm, so
/// a snooze or the ringing screen needs no storage.
///
/// `MainActivity.kt` recognises an alarm by [prefix]; change both together.
abstract final class AlarmPayload {
  static const String prefix = 'alarm?';

  static bool isAlarm(String? payload) => payload?.startsWith(prefix) ?? false;

  static String encode(ScheduledAlarm alarm) {
    final query = Uri(
      queryParameters: {
        'id': '${alarm.id}',
        'kind': alarm.kind.name,
        'at': '${alarm.ringAt.millisecondsSinceEpoch}',
        'title': alarm.title,
        'body': alarm.body,
        'stop': alarm.stopLabel,
        'snooze': alarm.snoozeLabel,
        'sound': alarm.sound.name,
        'origin': alarm.origin.name,
      },
    ).query;
    return '$prefix$query';
  }

  /// The alarm in [payload], or `null` when it isn't one.
  static ScheduledAlarm? decode(String? payload) {
    if (payload == null || !isAlarm(payload)) return null;
    final Map<String, String> values;
    try {
      values = Uri.splitQueryString(payload.substring(prefix.length));
    } on FormatException {
      return null;
    }
    final id = int.tryParse(values['id'] ?? '');
    final at = int.tryParse(values['at'] ?? '');
    final kind = AlarmKind.values.asNameMap()[values['kind']];
    final sound = AlarmSound.byName(values['sound']);
    final origin = AlarmOrigin.values.asNameMap()[values['origin']];
    if (id == null ||
        at == null ||
        kind == null ||
        sound == null ||
        origin == null) {
      return null;
    }
    return ScheduledAlarm(
      id: id,
      kind: kind,
      ringAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      title: values['title'] ?? '',
      body: values['body'] ?? '',
      stopLabel: values['stop'] ?? '',
      snoozeLabel: values['snooze'] ?? '',
      sound: sound,
      origin: origin,
    );
  }
}
