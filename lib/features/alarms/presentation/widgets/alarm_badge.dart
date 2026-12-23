import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/theme/app_colors.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Alarm" or "Notification". An alarm the phone doesn't allow says
/// "Notification", because that is what the user will get.
class AlarmBadge extends StatelessWidget {
  const new({required this.style, super.key});

  final AlarmStyle style;

  @override
  Widget build(BuildContext context) {
    final canRing = context.select<AlarmAccessBloc, bool>(
      (bloc) => bloc.state.canRing,
    );
    return ReminderKindBadge(isAlarm: style.rings && canRing);
  }
}

/// The badge itself, for a reminder that is always one of the two.
class ReminderKindBadge extends StatelessWidget {
  const new({required this.isAlarm, super.key});

  final bool isAlarm;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final colors = AppColors.of(context);
    final ink = isAlarm ? colors.onAccentContainer : colors.onSurfaceMuted;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: isAlarm ? colors.accentContainer : null,
        shape: StadiumBorder(
          side: isAlarm ? BorderSide.none : BorderSide(color: colors.hairline),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 4,
          children: [
            Icon(
              isAlarm ? Icons.alarm : Icons.notifications_none,
              size: 14,
              color: ink,
            ),
            Flexible(
              child: Text(
                isAlarm
                    ? localization.alarmOption
                    : localization.notificationOption,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
