import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_planner.dart';
import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';

/// "Try the alarm": rings a real one shortly, with time to lock the phone.
class TryAlarm {
  const new({required this.gateway, required this.clock});

  static const Duration delay = Duration(seconds: 10);

  final AlarmGateway gateway;
  final Clock clock;

  /// Rings [request], whose own time is ignored, after [delay].
  Future<Result<void, NotificationFailure>> call(
    AlarmRequest request,
    NotificationCopy copy,
  ) => gateway.schedule(
    AlarmPlanner.toAlarm(request, copy).asTrialAt(clock.now().add(delay)),
  );
}
