import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_planner.dart';
import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/alarms/sync_alarms.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/notifications/notification_copy.dart';
import 'package:fasomo/core/notifications/notification_reconciler.dart';
import 'package:fasomo/core/notifications/notification_tone.dart';
import 'package:fasomo/core/notifications/reminder_composer.dart';
import 'package:fasomo/core/notifications/reminder_coverage.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';
import 'package:fasomo/core/notifications/reminder_scheduler.dart';
import 'package:fasomo/core/notifications/reminder_source.dart';
import 'package:fasomo/core/notifications/reminder_timing.dart';
import 'package:fasomo/core/notifications/run_out_planner.dart';
import 'package:fasomo/core/notifications/scheduled_notification.dart';
import 'package:fasomo/core/usecases/usecase.dart';

/// The single entry point for every scheduling change: asks every
/// [ReminderSource], sets the wake-ups as alarms where the phone allows it,
/// composes everything else into notifications (merging same-day ones),
/// keeps the nearest within the budget and reconciles the OS pending set.
///
/// Run it after any reminder or fasting-log change, when the language, the
/// reminder tone or the alarm permission changes, and on every app start and
/// resume (which also refills the rolling window). If any source fails,
/// nothing is changed, so a read error never cancels what is already set.
class SyncNotifications
    implements
        UseCase<Future<Result<ReminderCoverage, Failure>>, NotificationCopy> {
  const new({
    required this.sources,
    required this.reconciler,
    required this.syncAlarms,
    required this.toneSource,
    required this.clock,
  });

  /// How far ahead occurrences are scheduled.
  static const int horizonDays = 60;

  /// How long after a wake-up its repeats come, where it can't ring.
  static const repeatsAfter = [Duration(minutes: 2), Duration(minutes: 4)];

  final List<ReminderSource> sources;
  final NotificationReconciler reconciler;
  final SyncAlarms syncAlarms;

  /// The sound every notification plays; read on each run.
  final NotificationToneSource toneSource;
  final Clock clock;

  @override
  Future<Result<ReminderCoverage, Failure>> call(NotificationCopy copy) async {
    final now = clock.now();
    final today = CalendarDays.dateOnly(now);
    final horizonEnd = CalendarDays.addDays(today, horizonDays);
    final occurrences = <ReminderOccurrence>[];
    for (final source in sources) {
      switch (source.occurrences(today: today, horizonDays: horizonDays)) {
        case Ok(:final value):
          occurrences.addAll(value);
        case Err(:final failure):
          return Err(failure);
      }
    }

    final plan = AlarmPlanner.plan(
      occurrences,
      copy: copy,
      now: now,
      horizonEnd: horizonEnd,
    );
    final alarms = await syncAlarms(plan.requests, copy);
    final (:desired, :coverage) = _notifications(
      requests: [
        ...ReminderComposer.compose(occurrences, copy),
        for (final alarm in alarms.unset) _asNotification(alarm),
      ],
      repeats: [
        if (alarms.repeats)
          for (final alarm in alarms.unset)
            for (final after in repeatsAfter)
              _asNotification(alarm, after: after),
      ],
      alarmsEndAt: alarms.ringing.isEmpty ? null : plan.endsAt,
      // Wake-ups sent as notifications end with the plan, not the horizon.
      fallbackEndsAt: alarms.unset.isEmpty ? null : plan.endsAt,
      horizonEnd: horizonEnd,
      now: now,
      copy: copy,
    );
    return switch (await reconciler.reconcile(desired)) {
      Ok() => Ok(coverage),
      Err(:final failure) => Err(failure),
    };
  }

  /// The notifications to hold, within the budget: the run-out notices
  /// first, then the nearest [requests], then [repeats] if there is room.
  ({List<ScheduledNotification> desired, ReminderCoverage coverage})
  _notifications({
    required List<ReminderRequest> requests,
    required List<ReminderRequest> repeats,
    required DateTime? alarmsEndAt,
    required DateTime? fallbackEndsAt,
    required DateTime horizonEnd,
    required DateTime now,
    required NotificationCopy copy,
  }) {
    List<ScheduledNotification> compute(
      List<ReminderRequest> requests,
      int budget,
    ) => ReminderScheduler.compute(
      requests: requests,
      now: now,
      tone: toneSource.notificationTone,
      budget: budget,
    );

    const budget = ReminderScheduler.defaultBudget;
    final upcoming = requests.where((r) => r.fireAt.isAfter(now)).length;
    final main = compute(requests, budget - RunOutPlanner.maxNotices);
    final coverage = ReminderCoverage(
      alarmsEndAt: alarmsEndAt,
      remindersEndAt: switch (main.lastOrNull) {
        null => null,
        final last when upcoming > main.length => _earliest(
          last.fireAt,
          fallbackEndsAt,
        ),
        _ => fallbackEndsAt ?? horizonEnd,
      },
    );
    final notices = compute(
      RunOutPlanner.plan(
        alarmsEndAt: coverage.alarmsEndAt,
        remindersEndAt: coverage.remindersEndAt,
        copy: copy,
      ),
      RunOutPlanner.maxNotices,
    );
    final room = budget - main.length - notices.length;
    return (
      desired: [...main, ...notices, ...compute(repeats, room)],
      coverage: coverage,
    );
  }

  static DateTime _earliest(DateTime a, DateTime? b) =>
      b != null && b.isBefore(a) ? b : a;

  static ReminderRequest _asNotification(
    AlarmRequest alarm, {
    Duration after = Duration.zero,
  }) {
    final fireAt = alarm.ringAt.add(after);
    final id = switch (alarm.kind) {
      AlarmKind.qiyam => 'qiyam',
      AlarmKind.suhoor => FastingMeal.suhoor.name,
      AlarmKind.qiyamAndSuhoor => 'qiyam.suhoor',
    };
    return ReminderRequest(
      reminderId: after == Duration.zero ? id : '$id.repeat${after.inMinutes}',
      fastingDate: CalendarDays.dateOnly(fireAt),
      timing: ReminderTiming.at(fireAt),
      title: alarm.title,
      body: alarm.body,
    );
  }
}
