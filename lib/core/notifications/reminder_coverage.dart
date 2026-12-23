import 'package:equatable/equatable.dart';

/// How far ahead the last sync could set alarms and reminders.
final class ReminderCoverage extends Equatable {
  const new({this.alarmsEndAt, this.remindersEndAt});

  static const none = ReminderCoverage();

  /// When the last alarm set rings, if more should follow it; else `null`.
  final DateTime? alarmsEndAt;

  /// When the notifications run out, or `null` when none are set.
  final DateTime? remindersEndAt;

  /// The first thing to run out, or `null` when nothing does.
  DateTime? get setUntil => switch ((alarmsEndAt, remindersEndAt)) {
    (final alarms?, final reminders?) =>
      alarms.isBefore(reminders) ? alarms : reminders,
    (final alarms, final reminders) => alarms ?? reminders,
  };

  @override
  List<Object?> get props => [alarmsEndAt, remindersEndAt];
}
