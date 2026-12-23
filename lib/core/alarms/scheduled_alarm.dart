import 'package:equatable/equatable.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/notifications/deterministic_id.dart';

/// What an alarm wakes the user for.
enum AlarmKind {
  qiyam,
  suhoor,

  /// Both, when they are too close together to ring twice.
  qiyamAndSuhoor,
}

/// Why an alarm is set.
enum AlarmOrigin {
  /// From the user's settings. The sync owns these.
  schedule,

  /// Ringing again after a snooze. The sync leaves these alone, so opening
  /// the app never silences a snoozed alarm.
  snooze,

  /// "Try the alarm". Left alone by the sync too.
  trial,
}

/// An alarm the OS should ring, fully resolved. It carries all its text, as
/// it can ring and be snoozed without the app running.
final class ScheduledAlarm extends Equatable {
  const new({
    required this.id,
    required this.kind,
    required this.ringAt,
    required this.title,
    required this.body,
    required this.stopLabel,
    required this.snoozeLabel,
    required this.sound,
    this.origin = AlarmOrigin.schedule,
  });

  /// How long a snooze lasts.
  static const snoozeDuration = Duration(minutes: 10);

  /// How long an unanswered alarm rings before it gives up.
  static const ringsFor = Duration(minutes: 10);

  /// Deterministic; see `DeterministicId`.
  final int id;
  final AlarmKind kind;

  /// The instant it rings (UTC).
  final DateTime ringAt;
  final String title;
  final String body;
  final String stopLabel;
  final String snoozeLabel;
  final AlarmSound sound;
  final AlarmOrigin origin;

  /// This alarm again, [snoozeDuration] after [now].
  ScheduledAlarm snoozedAt(DateTime now) =>
      _again(now.toUtc().add(snoozeDuration), AlarmOrigin.snooze);

  /// This alarm at [ringAt], as a trial.
  ScheduledAlarm asTrialAt(DateTime ringAt) =>
      _again(ringAt.toUtc(), AlarmOrigin.trial);

  ScheduledAlarm _again(DateTime ringAt, AlarmOrigin origin) => ScheduledAlarm(
    id: DeterministicId.of([
      origin.name,
      kind.name,
      ringAt.millisecondsSinceEpoch,
    ]),
    kind: kind,
    ringAt: ringAt,
    title: title,
    body: body,
    stopLabel: stopLabel,
    snoozeLabel: snoozeLabel,
    sound: sound,
    origin: origin,
  );

  @override
  List<Object> get props => [
    id,
    kind,
    ringAt,
    title,
    body,
    stopLabel,
    snoozeLabel,
    sound,
    origin,
  ];
}
