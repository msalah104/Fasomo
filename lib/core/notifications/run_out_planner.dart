import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';
import 'package:fasomo/core/notifications/reminder_scheduler.dart';
import 'package:fasomo/core/notifications/reminder_timing.dart';

/// Only so many alarms and reminders can be set ahead, and opening the app
/// sets more. This plans the notices for someone who doesn't open it: one
/// three days before they run out, and one on the last evening. Every sync
/// moves them forward, so anyone who opens the app never sees them.
///
/// Pure: no IO, no clock reads.
abstract final class RunOutPlanner {
  static const int daysBefore = 3;

  /// In the evening, when there is still time to act before the night.
  static const WallClockTime time = WallClockTime(20, 0);

  /// The most notices [plan] returns.
  static const int maxNotices = 4;

  /// The notices for [alarmsEndAt] and [remindersEndAt], either `null` when
  /// it doesn't run out. Two that end within [daysBefore] days of each other
  /// are one warning, about the earlier.
  static List<ReminderRequest> plan({
    required DateTime? alarmsEndAt,
    required DateTime? remindersEndAt,
    required NotificationCopy copy,
  }) {
    final areClose =
        alarmsEndAt != null &&
        remindersEndAt != null &&
        CalendarDays.between(alarmsEndAt, remindersEndAt).abs() <= daysBefore;
    final alarmsFirst = !areClose || !remindersEndAt.isBefore(alarmsEndAt);
    return [
      if (alarmsEndAt != null && alarmsFirst)
        ..._notices(alarmsEndAt, copy, alarms: true),
      if (remindersEndAt != null && !(areClose && alarmsFirst))
        ..._notices(remindersEndAt, copy, alarms: false),
    ];
  }

  static List<ReminderRequest> _notices(
    DateTime endsAt,
    NotificationCopy copy, {
    required bool alarms,
  }) {
    final lastDay = _lastEveningBefore(endsAt);
    return [
      for (final (day, isLast) in [
        (CalendarDays.addDays(lastDay, -daysBefore), false),
        (lastDay, true),
      ])
        ReminderRequest(
          reminderId: alarms ? 'runout.alarms' : 'runout.reminders',
          fastingDate: day,
          timing: const ReminderTiming(daysBefore: 0, time: time),
          title: copy.runOutTitle(alarms: alarms, isLast: isLast),
          body: copy.runOutBody(alarms: alarms, isLast: isLast),
        ),
    ];
  }

  /// The day of the last evening notice that still comes before [endsAt].
  static DateTime _lastEveningBefore(DateTime endsAt) {
    final day = CalendarDays.dateOnly(endsAt);
    final evening = DateTime(day.year, day.month, day.day, time.hour);
    return evening.isBefore(endsAt) ? day : CalendarDays.addDays(day, -1);
  }
}
