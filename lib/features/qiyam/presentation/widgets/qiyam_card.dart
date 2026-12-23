import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/core/presentation/duration_text.dart';
import 'package:fasomo/core/presentation/next_time_text.dart';
import 'package:fasomo/core/presentation/wake_up_card.dart';
import 'package:fasomo/core/presentation/wake_up_sheet.dart';
import 'package:fasomo/features/qiyam/presentation/bloc/qiyam_bloc.dart';
import 'package:fasomo/features/qiyam/presentation/widgets/qiyam_sheet.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Qiyam on the Reminders tab: when it next wakes the user, and its switch.
class QiyamCard extends StatelessWidget {
  const new({required this.alarmUi, super.key});

  final AlarmUi alarmUi;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return BlocConsumer<QiyamBloc, QiyamState>(
      listenWhen: (previous, current) =>
          current.failure != null && current != previous,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.settingSaveFailed)),
      ),
      builder: (context, state) {
        final settings = state.settings;
        return WakeUpCard(
          icon: Icons.nightlight_outlined,
          title: localization.qiyamReminder,
          badge: alarmUi.badge(settings.alarm),
          when: switch (state.nextAt) {
            _ when !settings.enabled => localization.reminderIsOff,
            null => localization.nightTimesMissing,
            final at => localization.nextTime(
              at,
              now: clock.now(),
              isAtNight: true,
              use24HourClock: MediaQuery.alwaysUse24HourFormatOf(context),
            ),
          },
          detail: switch (settings.minutesBeforeFajr) {
            null => localization.qiyamLastThirdSummary,
            final minutes => localization.timeBeforeFajr(
              localization.leadTime(minutes),
            ),
          },
          isOn: settings.enabled,
          onToggle: (on) => context.read<QiyamBloc>().add(
            QiyamSettingsChanged(settings.copyWith(enabled: on)),
          ),
          onTap: () => unawaited(
            WakeUpSheet.show(context, (_) => QiyamSheet(alarmUi: alarmUi)),
          ),
        );
      },
    );
  }
}
