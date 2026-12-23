import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/usecases/get_upcoming_nights.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/ramadan/domain/entities/suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_next_meals.dart';
import 'package:fasomo/features/ramadan/domain/usecases/get_suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/domain/usecases/save_suhoor_iftar_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The suhoor and iftar reminder settings, and when each reminds the user
/// next. A change shows at once and is
/// then saved; the app shell resyncs the notifications on every change.
/// The notifications follow what is saved, so a change that can't be saved
/// is undone.
class SuhoorIftarBloc extends Bloc<SuhoorIftarEvent, SuhoorIftarState> {
  /// Starts from the saved settings, read synchronously; unreadable ones
  /// show the defaults.
  new({
    required this.getSettings,
    required this.saveSettings,
    required this.getUpcomingNights,
    required this.getNextMeals,
  }) : super(
         SuhoorIftarState(
           settings: _saved(getSettings),
           night: getUpcomingNights(const NoParams()).firstOrNull,
           next: getNextMeals(const NoParams()),
         ),
       ) {
    on<SuhoorIftarSettingsChanged>(_onChanged, transformer: sequential());
    on<SuhoorIftarReloaded>(
      (event, emit) => emit(_stateFor(_saved(getSettings))),
    );
  }

  final GetSuhoorIftarSettings getSettings;
  final SaveSuhoorIftarSettings saveSettings;
  final GetUpcomingNights getUpcomingNights;
  final GetNextMeals getNextMeals;

  static SuhoorIftarSettings _saved(GetSuhoorIftarSettings getSettings) =>
      switch (getSettings(const NoParams())) {
        Ok(:final value) => value,
        Err() => SuhoorIftarSettings.defaults,
      };

  SuhoorIftarState _stateFor(
    SuhoorIftarSettings settings, {
    StorageFailure? failure,
  }) => SuhoorIftarState(
    settings: settings,
    night: getUpcomingNights(const NoParams()).firstOrNull,
    next: getNextMeals(const NoParams()),
    failure: failure,
  );

  Future<void> _onChanged(
    SuhoorIftarSettingsChanged event,
    Emitter<SuhoorIftarState> emit,
  ) async {
    final before = state.settings;
    if (event.settings == before) return;
    emit(state.withSettings(event.settings));
    switch (await saveSettings(event.settings)) {
      case Ok():
        // The next times come from what is saved.
        emit(_stateFor(event.settings));
      case Err(:final failure):
        emit(_stateFor(before, failure: failure));
    }
  }
}

sealed class SuhoorIftarEvent extends Equatable {
  const new();

  @override
  List<Object> get props => [];
}

/// Replaces the settings.
final class SuhoorIftarSettingsChanged extends SuhoorIftarEvent {
  const new(this.settings);

  final SuhoorIftarSettings settings;

  @override
  List<Object> get props => [settings];
}

/// Reads the saved settings and the next times again: after a restore, a new
/// location or prayer setting, or time passing.
final class SuhoorIftarReloaded extends SuhoorIftarEvent {
  const new();
}

class SuhoorIftarState extends Equatable {
  const new({
    required this.settings,
    this.night,
    this.next = NextMeals.none,
    this.failure,
  });

  final SuhoorIftarSettings settings;

  /// The night whose Fajr comes next, or `null` where there is none.
  final Night? night;

  /// When each reminds the user next.
  final NextMeals next;

  /// Set when the last change could not be saved (and was undone).
  final StorageFailure? failure;

  SuhoorIftarState withSettings(SuhoorIftarSettings settings) =>
      SuhoorIftarState(settings: settings, night: night, next: next);

  @override
  List<Object?> get props => [settings, night, next, failure];
}
