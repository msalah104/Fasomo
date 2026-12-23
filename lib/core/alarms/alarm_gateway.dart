import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_reconciler.dart' show AlarmReconciler;
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';

/// The port to the OS alarm scheduler, separate from notifications: an alarm
/// rings until it is stopped, through silent mode and Do Not Disturb. Only
/// [AlarmReconciler] and "Try the alarm" call it.
abstract interface class AlarmGateway {
  Future<Result<void, NotificationFailure>> schedule(ScheduledAlarm alarm);

  Future<Result<void, NotificationFailure>> cancel(int id);

  /// Ids of the alarms still to ring that came from the settings
  /// ([AlarmOrigin.schedule]); never a ringing, snoozed or trial one.
  Future<Result<Set<int>, NotificationFailure>> getPending();
}

/// Reads and asks for the permissions alarms need.
abstract interface class AlarmAccessGateway {
  Future<AlarmAccess> read();

  /// Asks to ring alarms, or opens the phone's settings once refused.
  Future<AlarmAccess> requestAlarms();

  /// Asks to cover the lock screen. Does nothing where that isn't a
  /// separate permission.
  Future<AlarmAccess> requestLockScreen();
}

/// The alarm ringing right now, on platforms where the app draws the ringing
/// screen (Android). iOS draws its own, so there it never emits.
abstract interface class RingingAlarms {
  /// Each alarm the user or the lock screen opens the app for.
  Stream<ScheduledAlarm> get opened;

  /// The alarm that started the app, if it is still ringing.
  Future<ScheduledAlarm?> launchAlarm();

  Future<void> stop(ScheduledAlarm alarm);

  /// Stops [alarm] and rings it again after [ScheduledAlarm.snoozeDuration].
  Future<void> snooze(ScheduledAlarm alarm);
}

/// [RingingAlarms] where the OS draws the ringing screen itself.
final class NoRingingAlarms implements RingingAlarms {
  const new();

  @override
  Stream<ScheduledAlarm> get opened => const Stream.empty();

  @override
  Future<ScheduledAlarm?> launchAlarm() async => null;

  @override
  Future<void> stop(ScheduledAlarm alarm) async {}

  @override
  Future<void> snooze(ScheduledAlarm alarm) async {}
}
