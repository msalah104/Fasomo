import 'dart:async';

import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/presentation/alarm_ui.dart';
import 'package:fasomo/core/presentation/notice_box.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_permission_sheet.dart';
import 'package:fasomo/features/alarms/presentation/widgets/feature_alarm_ui.dart';
import 'package:fasomo/features/home/presentation/bloc/sky_bloc.dart';
import 'package:fasomo/features/home/presentation/change_location.dart';
import 'package:fasomo/features/home/presentation/sky_text.dart';
import 'package:fasomo/features/qiyam/presentation/bloc/qiyam_bloc.dart';
import 'package:fasomo/features/qiyam/presentation/widgets/qiyam_card.dart';
import 'package:fasomo/features/ramadan/presentation/bloc/suhoor_iftar_bloc.dart';
import 'package:fasomo/features/ramadan/presentation/widgets/suhoor_iftar_reminders.dart';
import 'package:fasomo/features/reminders/presentation/bloc/reminder_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// "Suhoor, iftar and Qiyam" on the Reminders tab.
class NightSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    const AlarmUi alarmUi = FeatureAlarmUi();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              AppLocalizations.of(context).nightSectionTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const LocationNotice(),
          ],
        ),
        const QiyamCard(alarmUi: alarmUi),
        const SuhoorIftarReminderCards(alarmUi: alarmUi),
      ],
    );
  }
}

/// Says so while the times are for the stand-in location: an alarm set for
/// another city would ring at the wrong time.
class LocationNotice extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final location = context.select<SkyBloc, GeoPoint>(
      (bloc) => bloc.state.scene.location,
    );
    if (!location.isApproximate) return const SizedBox.shrink();
    final localization = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: NoticeBox(
        message: localization.ramadanTimesApproximate(
          localization.placeName(location),
        ),
        actionLabel: localization.locationSheetTitle,
        onAction: () => unawaited(changeLocation(context)),
      ),
    );
  }
}

/// Reads the night's times and the alarm permission again: the location, a
/// prayer setting or the day may have changed, or the user may be back from
/// the phone's settings.
void refreshNightAlarms(BuildContext context) {
  context.read<QiyamBloc>().add(const QiyamRefreshed());
  context.read<SuhoorIftarBloc>().add(const SuhoorIftarReloaded());
  context.read<AlarmAccessBloc>().add(const AlarmAccessRefreshed());
}

/// Keeps the OS alarms in step with the Qiyam and suhoor settings and the
/// alarm permission, and asks for that permission when the user first turns
/// an alarm on.
class NightAlarmSync extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<QiyamBloc, QiyamState>(
          listenWhen: (previous, current) =>
              previous.settings != current.settings,
          listener: (context, _) => _sync(context),
        ),
        BlocListener<QiyamBloc, QiyamState>(
          listenWhen: (previous, current) =>
              !previous.settings.wantsAlarm && current.settings.wantsAlarm,
          listener: (context, _) => unawaited(_askForQiyam(context)),
        ),
        BlocListener<SuhoorIftarBloc, SuhoorIftarState>(
          listenWhen: (previous, current) =>
              previous.settings != current.settings,
          listener: (context, _) => _sync(context),
        ),
        BlocListener<SuhoorIftarBloc, SuhoorIftarState>(
          listenWhen: (previous, current) =>
              !previous.settings.wantsAlarm && current.settings.wantsAlarm,
          listener: (context, _) => unawaited(_askForSuhoor(context)),
        ),
        BlocListener<AlarmAccessBloc, AlarmAccessState>(
          listenWhen: (previous, current) =>
              previous.access != null && previous.canRing != current.canRing,
          listener: (context, _) => _sync(context),
        ),
      ],
      child: child,
    );
  }

  static void _sync(BuildContext context) =>
      context.read<ReminderBloc>().add(const SyncRequested());

  static Future<void> _askForQiyam(BuildContext context) {
    final bloc = context.read<QiyamBloc>();
    return askForAlarms(
      context,
      onUseNotifications: () {
        final settings = bloc.state.settings;
        bloc.add(
          QiyamSettingsChanged(
            settings.copyWith(alarm: settings.alarm.copyWith(rings: false)),
          ),
        );
      },
    );
  }

  static Future<void> _askForSuhoor(BuildContext context) {
    final bloc = context.read<SuhoorIftarBloc>();
    return askForAlarms(
      context,
      onUseNotifications: () {
        final settings = bloc.state.settings;
        bloc.add(
          SuhoorIftarSettingsChanged(
            settings.copyWith(
              suhoorAlarm: settings.suhoorAlarm.copyWith(rings: false),
            ),
          ),
        );
      },
    );
  }
}
