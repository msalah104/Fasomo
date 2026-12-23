import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/alarms/try_alarm.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What the phone allows an alarm to do, and "Try the alarm". The app shell
/// resyncs the alarms whenever the answer changes.
class AlarmAccessBloc extends Bloc<AlarmAccessEvent, AlarmAccessState> {
  new({required this.gateway, required this.tryAlarm})
    : super(const AlarmAccessState()) {
    on<AlarmAccessEvent>(_onEvent, transformer: sequential());
  }

  final AlarmAccessGateway gateway;
  final TryAlarm tryAlarm;

  Future<void> _onEvent(
    AlarmAccessEvent event,
    Emitter<AlarmAccessState> emit,
  ) async {
    switch (event) {
      case AlarmAccessRefreshed():
        emit(AlarmAccessState(access: await gateway.read()));
      case AlarmsRequested():
        emit(AlarmAccessState(access: await gateway.requestAlarms()));
      case AlarmLockScreenRequested():
        emit(AlarmAccessState(access: await gateway.requestLockScreen()));
      case AlarmTrialRequested(:final request, :final copy):
        final result = await tryAlarm(request, copy);
        emit(
          AlarmAccessState(
            access: state.access,
            trial: switch (result) {
              Ok() => AlarmTrial.started,
              Err() => AlarmTrial.failed,
            },
          ),
        );
    }
  }
}

sealed class AlarmAccessEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Reads it again; the user may have changed it in the phone's settings.
final class AlarmAccessRefreshed extends AlarmAccessEvent {
  const new();
}

final class AlarmsRequested extends AlarmAccessEvent {
  const new();
}

final class AlarmLockScreenRequested extends AlarmAccessEvent {
  const new();
}

final class AlarmTrialRequested extends AlarmAccessEvent {
  const new(this.request, this.copy);

  final AlarmRequest request;
  final NotificationCopy copy;

  @override
  List<Object> get props => [request, copy];
}

enum AlarmTrial { started, failed }

final class AlarmAccessState extends Equatable {
  const new({this.access, this.trial});

  /// `null` until it has been read.
  final AlarmAccess? access;

  /// How the last "Try the alarm" went, until the access is read again.
  final AlarmTrial? trial;

  bool get canRing => access?.canRing ?? false;

  @override
  List<Object?> get props => [access, trial];
}
