import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/theme/app_colors.dart';
import 'package:fasomo/features/alarms/presentation/bloc/alarm_access_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Asks for whatever alarms still need. iOS has one system question; Android
/// has two settings pages, so a sheet explains them first. Does nothing when
/// alarms are allowed, or can't be.
Future<void> askForAlarms(
  BuildContext context, {
  required VoidCallback onUseNotifications,
}) async {
  final bloc = context.read<AlarmAccessBloc>();
  final access = bloc.state.access;
  if (access == null || !access.isSupported || access.isComplete) return;
  if (access.showsOnLockScreen == null) {
    bloc.add(const AlarmsRequested());
    return;
  }
  final prefersNotifications = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => const AlarmPermissionSheet(),
  );
  if (prefersNotifications ?? false) onUseNotifications();
}

/// "Let Fasomo wake you": the two Android permissions, each with what it is
/// for. Pops `true` for "Use notifications instead".
class AlarmPermissionSheet extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final bloc = context.read<AlarmAccessBloc>();
    final access = context.select<AlarmAccessBloc, AlarmAccess?>(
      (bloc) => bloc.state.access,
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              localization.alarmPermissionTitle,
              style: textTheme.displaySmall,
            ),
            Text(localization.alarmPermissionBody, style: textTheme.bodyMedium),
            _PermissionRow(
              icon: Icons.alarm,
              title: localization.alarmPermissionExact,
              detail: localization.alarmPermissionExactDetail,
              isAllowed: access?.canRing ?? false,
              onAllow: () => bloc.add(const AlarmsRequested()),
            ),
            _PermissionRow(
              icon: Icons.lock_outline,
              title: localization.alarmPermissionLock,
              detail: localization.alarmPermissionLockDetail,
              isAllowed: access?.showsOnLockScreen ?? false,
              onAllow: () => bloc.add(const AlarmLockScreenRequested()),
            ),
            Text(localization.alarmPermissionNote, style: textTheme.bodyMedium),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(localization.alarmPermissionDone),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(localization.alarmPermissionSkip),
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.detail,
    required this.isAllowed,
    required this.onAllow,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool isAllowed;
  final VoidCallback onAllow;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 12,
          children: [
            Icon(icon),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleMedium),
                  Text(detail, style: textTheme.bodyMedium),
                ],
              ),
            ),
            if (isAllowed)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Icon(Icons.check, size: 18, color: colors.fastWhiteDays),
                  Text(
                    localization.alarmPermissionAllowed,
                    style: textTheme.labelLarge?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              )
            else
              ElevatedButton(
                onPressed: onAllow,
                child: Text(localization.alarmPermissionAllow),
              ),
          ],
        ),
      ),
    );
  }
}
