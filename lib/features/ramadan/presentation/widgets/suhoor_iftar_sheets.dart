import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/core/presentation/duration_text.dart';
import 'package:fasomo/core/presentation/night_bar.dart';
import 'package:fasomo/core/presentation/wake_up_sheet.dart';
import 'package:fasomo/features/ramadan/domain/entities/suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/suhoor_iftar_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// When and how suhoor wakes the user. Every change is saved at once.
class SuhoorSheet extends StatelessWidget {
  const new({required this.alarmUi, super.key});

  final AlarmUi alarmUi;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final state = context.watch<SuhoorIftarBloc>().state;
    final settings = state.settings;
    void update(SuhoorIftarSettings next) =>
        context.read<SuhoorIftarBloc>().add(SuhoorIftarSettingsChanged(next));

    return WakeUpSheet(
      title: localization.suhoorReminder,
      subtitle: localization.suhoorSheetHint,
      isOn: settings.suhoorEnabled,
      onToggle: (on) => update(settings.copyWith(suhoorEnabled: on)),
      children: [
        const SizedBox(height: 16),
        switch (state.night) {
          final night? => NightBar(
            night: night,
            at: settings.suhoorTimeOn(night),
            rings: settings.suhoorAlarm.rings,
          ),
          null => Text(localization.nightTimesMissing),
        },
        const SizedBox(height: 16),
        Text(
          localization.suhoorHowLong,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        LeadTimeChips(
          options: SuhoorIftarSettings.suhoorOptions,
          selected: settings.suhoorMinutesBeforeFajr,
          labelOf: localization.leadTime,
          onSelected: (minutes) =>
              update(settings.copyWith(suhoorMinutesBeforeFajr: minutes)),
        ),
        const SizedBox(height: 8),
        const _OtherDaysSwitch(),
        const SizedBox(height: 8),
        alarmUi.options(
          kind: AlarmKind.suhoor,
          style: settings.suhoorAlarm,
          onChanged: (alarm) => update(settings.copyWith(suhoorAlarm: alarm)),
        ),
      ],
    );
  }
}

/// When iftar reminds the user: always a normal notification.
class IftarSheet extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final settings = context.select<SuhoorIftarBloc, SuhoorIftarSettings>(
      (bloc) => bloc.state.settings,
    );
    void update(SuhoorIftarSettings next) =>
        context.read<SuhoorIftarBloc>().add(SuhoorIftarSettingsChanged(next));

    return WakeUpSheet(
      title: localization.iftarReminder,
      subtitle: localization.iftarSheetHint,
      isOn: settings.iftarEnabled,
      onToggle: (on) => update(settings.copyWith(iftarEnabled: on)),
      children: [
        const SizedBox(height: 16),
        LeadTimeChips(
          options: SuhoorIftarSettings.iftarOptions,
          selected: settings.iftarMinutesBeforeMaghrib,
          labelOf: localization.iftarMinutesBefore,
          onSelected: (minutes) =>
              update(settings.copyWith(iftarMinutesBeforeMaghrib: minutes)),
        ),
        const SizedBox(height: 8),
        const _OtherDaysSwitch(),
      ],
    );
  }
}

/// Shared by both meals, as a fasting day has both.
class _OtherDaysSwitch extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final settings = context.select<SuhoorIftarBloc, SuhoorIftarSettings>(
      (bloc) => bloc.state.settings,
    );
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(localization.suhoorIftarOtherDays),
      subtitle: Text(localization.suhoorIftarOtherDaysDetail),
      value: settings.onOtherFastingDays,
      onChanged: (on) => context.read<SuhoorIftarBloc>().add(
        SuhoorIftarSettingsChanged(settings.copyWith(onOtherFastingDays: on)),
      ),
    );
  }
}
