import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';

/// In-memory OS alarms and the permission to ring them. Not allowed until a
/// test says so.
class FakeAlarmGateway implements AlarmGateway, AlarmAccessGateway {
  final Map<int, ScheduledAlarm> pending = {};
  final List<int> scheduledIds = [];
  final List<int> cancelledIds = [];

  AlarmAccess access = const AlarmAccess(
    permission: AlarmPermission.notAllowed,
    showsOnLockScreen: false,
  );

  /// What [requestAlarms] and [requestLockScreen] change [access] to.
  AlarmAccess? grants;

  /// More alarms than this are refused, as AlarmKit does at its limit.
  int limit = 1000;

  /// When set, every call fails with this failure.
  NotificationFailure? failWith;

  void allow() =>
      access = const AlarmAccess(permission: AlarmPermission.allowed);

  @override
  Future<Result<void, NotificationFailure>> schedule(
    ScheduledAlarm alarm,
  ) async {
    if (failWith case final failure?) return Err(failure);
    if (pending.length >= limit) {
      return const Err(NotificationPlatformFailed('limit'));
    }
    pending[alarm.id] = alarm;
    scheduledIds.add(alarm.id);
    return const Ok(null);
  }

  @override
  Future<Result<void, NotificationFailure>> cancel(int id) async {
    if (failWith case final failure?) return Err(failure);
    pending.remove(id);
    cancelledIds.add(id);
    return const Ok(null);
  }

  @override
  Future<Result<Set<int>, NotificationFailure>> getPending() async {
    if (failWith case final failure?) return Err(failure);
    return Ok({
      for (final alarm in pending.values)
        if (alarm.origin == AlarmOrigin.schedule) alarm.id,
    });
  }

  @override
  Future<AlarmAccess> read() async => access;

  @override
  Future<AlarmAccess> requestAlarms() async => access = grants ?? access;

  @override
  Future<AlarmAccess> requestLockScreen() async => access = grants ?? access;
}
