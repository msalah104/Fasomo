import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/core/presentation/duration_text.dart';
import 'package:fasomo/core/presentation/night_bar.dart';
import 'package:fasomo/core/presentation/wake_up_sheet.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/presentation/bloc/qiyam_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// When and how Qiyam wakes the user. Every change is saved at once.
class QiyamSheet extends StatelessWidget {
  const new({required this.alarmUi, super.key});

  final AlarmUi alarmUi;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final state = context.watch<QiyamBloc>().state;
    final settings = state.settings;
    void update(QiyamSettings next) =>
        context.read<QiyamBloc>().add(QiyamSettingsChanged(next));

    return WakeUpSheet(
      title: localization.qiyamReminder,
      subtitle: localization.qiyamEveryNight,
      isOn: settings.enabled,
      onToggle: (on) => update(settings.copyWith(enabled: on)),
      children: [
        const SizedBox(height: 16),
        switch (state.night) {
          final night? => NightBar(
            night: night,
            at: settings.timeOn(night),
            rings: settings.alarm.rings,
            highlightsLastThird: settings.isLastThird,
          ),
          null => Text(localization.nightTimesMissing),
        },
        const SizedBox(height: 8),
        RadioGroup<bool>(
          groupValue: settings.isLastThird,
          onChanged: (isLastThird) => update(
            settings.withMinutesBeforeFajr(
              (isLastThird ?? true) ? null : QiyamSettings.defaultMinutes,
            ),
          ),
          child: Column(
            children: [
              RadioListTile(
                contentPadding: EdgeInsets.zero,
                value: true,
                title: Text(localization.qiyamLastThird),
                subtitle: Text(localization.qiyamLastThirdDetail),
              ),
              RadioListTile(
                contentPadding: EdgeInsets.zero,
                value: false,
                title: Text(localization.qiyamBeforeFajr),
                subtitle: Text(localization.qiyamBeforeFajrDetail),
              ),
            ],
          ),
        ),
        if (!settings.isLastThird)
          LeadTimeChips(
            options: QiyamSettings.options,
            selected: settings.minutesBeforeFajr,
            labelOf: localization.leadTime,
            onSelected: (minutes) =>
                update(settings.withMinutesBeforeFajr(minutes)),
          ),
        const SizedBox(height: 16),
        alarmUi.options(
          kind: AlarmKind.qiyam,
          style: settings.alarm,
          onChanged: (alarm) => update(settings.copyWith(alarm: alarm)),
        ),
      ],
    );
  }
}
