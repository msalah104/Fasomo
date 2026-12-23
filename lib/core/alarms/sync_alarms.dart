import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_planner.dart';
import 'package:fasomo/core/alarms/alarm_reconciler.dart';
import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';

/// What came of setting the wake-ups.
final class AlarmSyncResult {
  const new({
    required this.ringing,
    required this.unset,
    required this.repeats,
  });

  /// Set as real alarms.
  final List<AlarmRequest> ringing;

  /// Not possible as alarms, so they must go out as notifications.
  final List<AlarmRequest> unset;

  /// Whether an [unset] one should be repeated, because this phone can never
  /// ring it.
  final bool repeats;
}

/// Sets the wake-ups as alarms where the phone allows it. Part of the one
/// notification sync, never run on its own.
class SyncAlarms {
  const new({required this.access, required this.reconciler});

  final AlarmAccessGateway access;
  final AlarmReconciler reconciler;

  Future<AlarmSyncResult> call(
    List<AlarmRequest> requests,
    NotificationCopy copy,
  ) async {
    final current = await access.read();
    if (!current.canRing) {
      // Clears alarms left from before the permission was taken away.
      if (current.isSupported) await reconciler.reconcile(const []);
      return AlarmSyncResult(
        ringing: const [],
        unset: requests,
        repeats: current.permission == AlarmPermission.unsupported,
      );
    }
    final alarms = {
      for (final request in requests)
        request: AlarmPlanner.toAlarm(request, copy),
    };
    final active = await reconciler.reconcile([...alarms.values]);
    bool isSet(AlarmRequest request) => active.contains(alarms[request]!.id);
    return AlarmSyncResult(
      ringing: [...requests.where(isSet)],
      unset: [...requests.where((request) => !isSet(request))],
      repeats: false,
    );
  }
}
