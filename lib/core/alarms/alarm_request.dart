import 'package:equatable/equatable.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';

/// One wake-up, with its text, before the sync decides whether the phone can
/// ring it or has to send it as a notification.
final class AlarmRequest extends Equatable {
  const new({
    required this.kind,
    required this.ringAt,
    required this.title,
    required this.body,
    required this.sound,
  });

  final AlarmKind kind;

  /// The local minute it rings.
  final DateTime ringAt;
  final String title;
  final String body;
  final AlarmSound sound;

  @override
  List<Object> get props => [kind, ringAt, title, body, sound];
}
