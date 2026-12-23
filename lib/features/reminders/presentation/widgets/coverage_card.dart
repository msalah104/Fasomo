import 'package:fasomo/core/theme/app_colors.dart';
import 'package:fasomo/features/reminders/presentation/bloc/reminder_bloc.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

/// "Set until Mon, Mar 15": how far ahead the phone holds alarms and
/// reminders, and that opening the app adds more. Hidden with nothing set.
class CoverageCard extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    final colors = AppColors.of(context);
    final until = context.select<ReminderBloc, DateTime?>(
      (bloc) => bloc.state.coverage.setUntil,
    );
    if (until == null) return const SizedBox.shrink();
    return Card(
      margin: EdgeInsets.zero,
      color: colors.accentContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Icon(Icons.refresh, color: colors.onAccentContainer),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localization.coverageTitle(
                      DateFormat.MMMEd(localization.localeName).format(until),
                    ),
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.onAccentContainer,
                    ),
                  ),
                  Text(
                    localization.coverageBody,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onAccentContainer,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
