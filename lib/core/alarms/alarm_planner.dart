import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/notifications/deterministic_id.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';

/// The wake-ups to set now.
final class AlarmPlan {
  const new({required this.requests, required this.endsAt});

  /// Soonest first.
  final List<AlarmRequest> requests;

  /// When the last of [requests] rings, if more would follow it, so the user
  /// has to open the app to keep them coming. `null` when they end by
  /// themselves, e.g. suhoor after Ramadan.
  final DateTime? endsAt;
}

/// Pure alarm math: which wake-ups to set, and as what. No IO, no clock
/// reads.
abstract final class AlarmPlanner {
  /// How many days with a wake-up are set ahead. Each app open tops them up.
  static const int days = 14;

  /// Wake-ups closer together than this ring once, at the earlier time.
  static const Duration mergeWithin = Duration(minutes: 15);

  /// The wake-ups in [occurrences] after [now], for the next [days] days
  /// that have one. [horizonEnd] is the day [occurrences] stop at.
  static AlarmPlan plan(
    List<ReminderOccurrence> occurrences, {
    required NotificationCopy copy,
    required DateTime now,
    required DateTime horizonEnd,
  }) {
    final upcoming = [
      for (final occurrence in occurrences)
        if (_requestFor(occurrence, copy) case final request?
            when request.ringAt.isAfter(now))
          request,
    ]..sort((a, b) => a.ringAt.compareTo(b.ringAt));
    final merged = _merge(upcoming, copy);

    final kept = <AlarmRequest>[];
    final keptDays = <DateTime>{};
    for (final request in merged) {
      final day = CalendarDays.dateOnly(request.ringAt);
      if (keptDays.length == days && !keptDays.contains(day)) break;
      keptDays.add(day);
      kept.add(request);
    }
    if (kept.isEmpty) return const AlarmPlan(requests: [], endsAt: null);

    // The next one may lie just past the days that were looked at.
    final last = kept.last.ringAt;
    final reachesHorizon = CalendarDays.between(last, horizonEnd) <= 1;
    final isCutShort = kept.length < merged.length || reachesHorizon;
    return AlarmPlan(requests: kept, endsAt: isCutShort ? last : null);
  }

  /// [request] as the alarm the OS holds.
  static ScheduledAlarm toAlarm(AlarmRequest request, NotificationCopy copy) {
    final ringAt = request.ringAt.toUtc();
    final stop = copy.alarmStop;
    final snooze = copy.alarmSnooze(ScheduledAlarm.snoozeDuration.inMinutes);
    return ScheduledAlarm(
      id: DeterministicId.of([
        'alarm',
        request.kind.name,
        ringAt.toIso8601String(),
        request.title,
        request.body,
        request.sound.name,
        stop,
        snooze,
      ]),
      kind: request.kind,
      ringAt: ringAt,
      title: request.title,
      body: request.body,
      stopLabel: stop,
      snoozeLabel: snooze,
      sound: request.sound,
    );
  }

  static AlarmRequest? _requestFor(
    ReminderOccurrence occurrence,
    NotificationCopy copy,
  ) => switch (occurrence) {
    QiyamOccurrence(:final style) when style.rings => AlarmRequest(
      kind: AlarmKind.qiyam,
      ringAt: occurrence.fireAt,
      title: copy.qiyamTitle(isLastThird: occurrence.isLastThird),
      body: copy.qiyamBody(occurrence.fajr),
      sound: style.sound,
    ),
    SuhoorIftarOccurrence(meal: FastingMeal.suhoor, alarm: final style?)
        when style.rings =>
      AlarmRequest(
        kind: AlarmKind.suhoor,
        ringAt: occurrence.fireAt,
        title: copy.suhoorTitle(occurrence.minutesBefore),
        body: copy.suhoorBody(occurrence.prayerTime),
        sound: style.sound,
      ),
    _ => null,
  };

  /// Joins a Qiyam and a suhoor wake-up that are [mergeWithin] of each other.
  static List<AlarmRequest> _merge(
    List<AlarmRequest> sorted,
    NotificationCopy copy,
  ) {
    final merged = <AlarmRequest>[];
    for (final request in sorted) {
      final previous = merged.lastOrNull;
      if (previous != null &&
          previous.kind != request.kind &&
          previous.kind != AlarmKind.qiyamAndSuhoor &&
          request.ringAt.difference(previous.ringAt) <= mergeWithin) {
        final suhoor = previous.kind == AlarmKind.suhoor ? previous : request;
        merged.last = AlarmRequest(
          kind: AlarmKind.qiyamAndSuhoor,
          ringAt: previous.ringAt,
          title: copy.qiyamAndSuhoorTitle,
          body: suhoor.body,
          sound: previous.sound,
        );
      } else {
        merged.add(request);
      }
    }
    return merged;
  }
}
