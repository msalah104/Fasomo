import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/core/presentation/duration_text.dart';
import 'package:fasomo/core/presentation/next_time_text.dart';
import 'package:fasomo/core/presentation/wake_up_card.dart';
import 'package:fasomo/core/presentation/wake_up_sheet.dart';
import 'package:fasomo/features/ramadan/domain/entities/suhoor_iftar_settings.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/suhoor_iftar_bloc.dart';
import 'package:fasomo/features/ramadan/presentation/widgets/suhoor_iftar_sheets.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Suhoor and iftar on the Reminders tab, a card each: when it comes next,
/// and its switch.
class SuhoorIftarReminderCards extends StatelessWidget {
  const new({required this.alarmUi, super.key});

  final AlarmUi alarmUi;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return BlocConsumer<SuhoorIftarBloc, SuhoorIftarState>(
      listenWhen: (previous, current) =>
          current.failure != null && current != previous,
      listener: (context, _) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localization.settingSaveFailed)),
      ),
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          _suhoorCard(context, state, localization),
          _iftarCard(context, state, localization),
        ],
      ),
    );
  }

  Widget _suhoorCard(
    BuildContext context,
    SuhoorIftarState state,
    AppLocalizations localization,
  ) {
    final settings = state.settings;
    return WakeUpCard(
      icon: Icons.ramen_dining_outlined,
      title: localization.suhoorReminder,
      badge: alarmUi.badge(settings.suhoorAlarm),
      when: _when(
        context,
        state.next.suhoor,
        isOn: settings.suhoorEnabled,
        isAtNight: true,
      ),
      detail: localization.timeBeforeFajr(
        localization.leadTime(settings.suhoorMinutesBeforeFajr),
      ),
      isOn: settings.suhoorEnabled,
      onToggle: (on) => _update(context, settings.copyWith(suhoorEnabled: on)),
      onTap: () => unawaited(
        WakeUpSheet.show(context, (_) => SuhoorSheet(alarmUi: alarmUi)),
      ),
    );
  }

  Widget _iftarCard(
    BuildContext context,
    SuhoorIftarState state,
    AppLocalizations localization,
  ) {
    final settings = state.settings;
    return WakeUpCard(
      icon: Icons.wb_twilight,
      title: localization.iftarReminder,
      badge: alarmUi.badge(const AlarmStyle(rings: false)),
      when: _when(
        context,
        state.next.iftar,
        isOn: settings.iftarEnabled,
        isAtNight: false,
      ),
      detail: localization.iftarMinutesBefore(
        settings.iftarMinutesBeforeMaghrib,
      ),
      isOn: settings.iftarEnabled,
      onToggle: (on) => _update(context, settings.copyWith(iftarEnabled: on)),
      onTap: () => unawaited(
        WakeUpSheet.show(context, (_) => const IftarSheet()),
      ),
    );
  }

  static void _update(BuildContext context, SuhoorIftarSettings settings) =>
      context.read<SuhoorIftarBloc>().add(SuhoorIftarSettingsChanged(settings));

  static String _when(
    BuildContext context,
    DateTime? at, {
    required bool isOn,
    required bool isAtNight,
  }) {
    final localization = AppLocalizations.of(context);
    if (!isOn) return localization.reminderIsOff;
    if (at == null) return localization.startsWithRamadan;
    return localization.nextTime(
      at,
      now: clock.now(),
      isAtNight: isAtNight,
      use24HourClock: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }
}
