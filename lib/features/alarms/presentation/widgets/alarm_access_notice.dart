import 'dart:async';

import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/presentation/notice_box.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/features/alarms/presentation/widgets/alarm_permission_sheet.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Says plainly when an alarm can't ring on this phone, and offers to allow
/// it. Empty when everything is allowed.
class AlarmAccessNotice extends StatelessWidget {
  const new({required this.onUseNotifications, super.key});

  /// The user chose notifications over allowing alarms.
  final VoidCallback onUseNotifications;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final access = context.select<AlarmAccessBloc, AlarmAccess?>(
      (bloc) => bloc.state.access,
    );
    if (access == null || access.isComplete) return const SizedBox.shrink();
    final message = switch (access.permission) {
      AlarmPermission.unsupported => localization.alarmUnsupported,
      AlarmPermission.notAllowed ||
      AlarmPermission.refused => localization.alarmNotAllowed,
      AlarmPermission.allowed => localization.alarmLockScreenOff,
    };
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: NoticeBox(
        message: message,
        actionLabel: access.isSupported ? localization.alarmAllow : null,
        onAction: () => unawaited(
          askForAlarms(context, onUseNotifications: onUseNotifications),
        ),
      ),
    );
  }
}
