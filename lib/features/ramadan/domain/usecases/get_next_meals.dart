import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';
import 'package:fasomo/core/notifications/sync_notifications.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/ramadan/domain/suhoor_iftar_reminder_source.dart';

/// When suhoor and iftar next remind the user, or `null` when that isn't
/// within the days the sync looks at (no fasting day soon, or switched off).
class GetNextMeals implements UseCase<NextMeals, NoParams> {
  const new({required this.source, required this.clock});

  final SuhoorIftarReminderSource source;
  final Clock clock;

  @override
  NextMeals call(NoParams params) {
    final now = clock.now();
    final upcoming = switch (source.occurrences(
      today: CalendarDays.dateOnly(now),
      horizonDays: SyncNotifications.horizonDays,
    )) {
      Ok(:final value) => value.whereType<SuhoorIftarOccurrence>().where(
        (occurrence) => occurrence.fireAt.isAfter(now),
      ),
      Err() => const <SuhoorIftarOccurrence>[],
    };
    DateTime? next(FastingMeal meal) => upcoming
        .where((occurrence) => occurrence.meal == meal)
        .firstOrNull
        ?.fireAt;
    return NextMeals(
      suhoor: next(FastingMeal.suhoor),
      iftar: next(FastingMeal.iftar),
    );
  }
}

/// The next reminder of each meal, in local time.
final class NextMeals extends Equatable {
  const new({this.suhoor, this.iftar});

  static const none = NextMeals();

  final DateTime? suhoor;
  final DateTime? iftar;

  @override
  List<Object?> get props => [suhoor, iftar];
}
