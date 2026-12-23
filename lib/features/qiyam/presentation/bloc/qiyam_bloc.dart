import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/usecases/get_qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/usecases/save_qiyam_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Qiyam settings and the next night they apply to. A change shows at
/// once and is then saved; the app shell resyncs the alarms on every change.
/// The alarms follow what is saved, so a change that can't be saved is
/// undone.
class QiyamBloc extends Bloc<QiyamEvent, QiyamState> {
  /// Starts from the saved settings, read synchronously; unreadable ones
  /// show the defaults.
  new({
    required this.getSettings,
    required this.saveSettings,
    required this.getUpcomingNights,
    required this.clock,
  }) : super(_stateFor(_saved(getSettings), getUpcomingNights, clock)) {
    on<QiyamSettingsChanged>(_onChanged, transformer: sequential());
    on<QiyamRefreshed>(
      (event, emit) => emit(
        _stateFor(_saved(getSettings), getUpcomingNights, clock),
      ),
    );
  }

  final GetQiyamSettings getSettings;
  final SaveQiyamSettings saveSettings;
  final GetUpcomingNights getUpcomingNights;
  final Clock clock;

  static QiyamSettings _saved(GetQiyamSettings getSettings) =>
      switch (getSettings(const NoParams())) {
        Ok(:final value) => value,
        Err() => QiyamSettings.defaults,
      };

  /// [settings] with the first night they haven't rung on yet.
  static QiyamState _stateFor(
    QiyamSettings settings,
    GetUpcomingNights getUpcomingNights,
    Clock clock, {
    StorageFailure? failure,
  }) {
    final now = clock.now();
    return QiyamState(
      settings: settings,
      night: getUpcomingNights(const NoParams())
          .where((night) => settings.timeOn(night).isAfter(now))
          .firstOrNull,
      failure: failure,
    );
  }

  Future<void> _onChanged(
    QiyamSettingsChanged event,
    Emitter<QiyamState> emit,
  ) async {
    final before = state.settings;
    if (event.settings == before) return;
    emit(_stateFor(event.settings, getUpcomingNights, clock));
    if (await saveSettings(event.settings) case Err(:final failure)) {
      emit(_stateFor(before, getUpcomingNights, clock, failure: failure));
    }
  }
}

sealed class QiyamEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Replaces the settings.
final class QiyamSettingsChanged extends QiyamEvent {
  const new(this.settings);

  final QiyamSettings settings;

  @override
  List<Object> get props => [settings];
}

/// Reads the saved settings and the night again: after a restore, a new
/// location or prayer setting, or time passing.
final class QiyamRefreshed extends QiyamEvent {
  const new();
}

class QiyamState extends Equatable {
  const new({required this.settings, this.night, this.failure});

  final QiyamSettings settings;

  /// The next night it applies to, or `null` where there is none.
  final Night? night;

  /// Set when the last change could not be saved (and was undone).
  final StorageFailure? failure;

  /// When it next wakes the user (UTC).
  DateTime? get nextAt => switch (night) {
    final night? => settings.timeOn(night),
    null => null,
  };

  @override
  List<Object?> get props => [settings, night, failure];
}
