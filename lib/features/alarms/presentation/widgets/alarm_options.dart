import 'package:fasomo/core/alarms/alarm_request.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/localized_notification_copy.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_access_notice.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_sound_tile.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How one wake-up reaches the user: alarm or notification and, for an
/// alarm, its sound, its snooze and a way to try it.
class AlarmOptions extends StatelessWidget {
  const new({
    required this.kind,
    required this.style,
    required this.onChanged,
    super.key,
  });

  final AlarmKind kind;
  final AlarmStyle style;
  final ValueChanged<AlarmStyle> onChanged;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final state = context.watch<AlarmAccessBloc>().state;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: [
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.alarm),
              label: Text(localization.alarmOption),
            ),
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.notifications_none),
              label: Text(localization.notificationOption),
            ),
          ],
          selected: {style.rings},
          onSelectionChanged: (choice) =>
              onChanged(style.copyWith(rings: choice.single)),
        ),
        if (style.rings) ...[
          AlarmAccessNotice(
            onUseNotifications: () => onChanged(style.copyWith(rings: false)),
          ),
          if (state.canRing) ...[
            AlarmSoundTile(
              sound: style.sound,
              onChanged: (sound) => onChanged(style.copyWith(sound: sound)),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.snooze),
              title: Text(localization.alarmSnoozeLabel),
              trailing: Text(
                localization.durationMinutes(
                  ScheduledAlarm.snoozeDuration.inMinutes,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _TryButton(kind: kind, sound: style.sound, trial: state.trial),
          ],
        ],
      ],
    );
  }
}

class _TryButton extends StatelessWidget {
  const new({required this.kind, required this.sound, required this.trial});

  final AlarmKind kind;
  final AlarmSound sound;
  final AlarmTrial? trial;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        OutlinedButton(
          onPressed: () => context.read<AlarmAccessBloc>().add(
            AlarmTrialRequested(
              AlarmRequest(
                kind: kind,
                // Replaced by the trial's own time.
                ringAt: DateTime(0),
                title: switch (kind) {
                  AlarmKind.qiyam => localization.qiyamNotificationTitle,
                  AlarmKind.suhoor => localization.suhoorReminder,
                  AlarmKind.qiyamAndSuhoor =>
                    localization.qiyamSuhoorNotificationTitle,
                },
                body: localization.alarmTryBody,
                sound: sound,
              ),
              LocalizedNotificationCopy(localization),
            ),
          ),
          child: Text(localization.alarmTry),
        ),
        // Inline: a snack bar would open behind the sheet.
        if (trial case final trial?)
          Semantics(
            liveRegion: true,
            child: Text(
              switch (trial) {
                AlarmTrial.started => localization.alarmTryStarted,
                AlarmTrial.failed => localization.alarmTryFailed,
              },
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}
