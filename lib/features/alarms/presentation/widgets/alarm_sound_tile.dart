import 'dart:async';

import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// The alarm's sound; tapping it opens the choices. "Try the alarm" plays
/// the chosen one.
class AlarmSoundTile extends StatelessWidget {
  const new({required this.sound, required this.onChanged, super.key});

  final AlarmSound sound;
  final ValueChanged<AlarmSound> onChanged;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.music_note_outlined),
      title: Text(localization.alarmSoundLabel),
      subtitle: Text(localization.alarmSoundName(sound)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => unawaited(_choose(context)),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final choice = await showDialog<AlarmSound>(
      context: context,
      builder: (context) {
        final localization = AppLocalizations.of(context);
        return SimpleDialog(
          title: Text(localization.alarmSoundLabel),
          children: [
            for (final option in AlarmSound.values)
              ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                // The tick, not only the colour, marks the current choice.
                leading: option == sound
                    ? const Icon(Icons.check)
                    : const SizedBox.square(dimension: 24),
                title: Text(localization.alarmSoundName(option)),
                selected: option == sound,
                onTap: () => Navigator.of(context).pop(option),
              ),
          ],
        );
      },
    );
    if (choice != null && choice != sound) onChanged(choice);
  }
}

extension on AppLocalizations {
  String alarmSoundName(AlarmSound sound) => switch (sound) {
    AlarmSound.systemAlarm => alarmSoundSystem,
    AlarmSound.softChime => notificationToneSoftChime,
    AlarmSound.bell => notificationToneBell,
    AlarmSound.gentle => notificationToneGentle,
  };
}
