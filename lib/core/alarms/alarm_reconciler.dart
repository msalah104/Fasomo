import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/result.dart';

/// Makes the OS's pending alarms equal to the desired ones. Idempotent.
class AlarmReconciler {
  const new(this._gateway);

  final AlarmGateway _gateway;

  /// The ids of the [desired] alarms that are now set. One the OS refuses is
  /// left out instead of stopping the rest, so the caller can still send it
  /// as a notification.
  Future<Set<int>> reconcile(List<ScheduledAlarm> desired) async {
    final Set<int> pending;
    switch (await _gateway.getPending()) {
      case Ok(:final value):
        pending = value;
      case Err():
        return const {};
    }

    final desiredIds = {for (final alarm in desired) alarm.id};
    for (final id in pending.difference(desiredIds)) {
      // One that can't be cancelled is tried again at the next sync.
      await _gateway.cancel(id);
    }
    final active = pending.intersection(desiredIds);
    for (final alarm in desired) {
      if (active.contains(alarm.id)) continue;
      if (await _gateway.schedule(alarm) case Ok()) active.add(alarm.id);
    }
    return active;
  }
}
