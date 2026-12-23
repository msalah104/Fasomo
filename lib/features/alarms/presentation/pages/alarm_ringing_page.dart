import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/presentation/prayer_text.dart';
import 'package:fasomo/core/theme/sky_palette.dart';
import 'package:fasomo/features/alarms/presentation/widgets/ringing_sky_painter.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The deep-night sky, whatever the hour of the alarm.
final SkyPalette _night = SkyPalette.forSunAltitude(-18);

/// The full-screen ringing alarm on Android, also over the lock screen. The
/// notification makes the sound; this only shows it and ends it. Always a
/// night sky, whatever the app's theme: it is seen in a dark room.
class AlarmRingingPage extends StatelessWidget {
  const new({
    required this.alarm,
    required this.onStop,
    required this.onSnooze,
    super.key,
  });

  final ScheduledAlarm alarm;
  final VoidCallback onStop;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Material(
        color: _night.ground,
        child: CustomPaint(
          painter: RingingSkyPainter(at: alarm.ringAt),
          child: SafeArea(
            child: LayoutBuilder(
              // Scrolls only when large text needs more than the screen.
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(height: constraints.maxHeight * 0.26),
                        _AlarmText(alarm: alarm),
                        SizedBox(height: constraints.maxHeight * 0.16),
                        _Buttons(
                          alarm: alarm,
                          onStop: onStop,
                          onSnooze: onSnooze,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AlarmText extends StatelessWidget {
  const new({required this.alarm});

  final ScheduledAlarm alarm;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          switch (alarm.kind) {
            AlarmKind.qiyam => localization.qiyamReminder,
            AlarmKind.suhoor => localization.suhoorReminder,
            AlarmKind.qiyamAndSuhoor => localization.nightAlarmBoth,
          },
          textAlign: TextAlign.center,
          style: textTheme.displaySmall?.copyWith(color: _night.logoInk),
        ),
        FittedBox(
          child: Text(
            localization.prayerTime(
              alarm.ringAt,
              use24HourClock: MediaQuery.alwaysUse24HourFormatOf(context),
            ),
            style: textTheme.displayLarge?.copyWith(
              color: _night.groundInk,
              fontSize: 72,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          alarm.title,
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(
            color: _night.groundInk,
            fontSize: 18,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          alarm.body,
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(
            color: _night.groundInk.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _Buttons extends StatelessWidget {
  const new({
    required this.alarm,
    required this.onStop,
    required this.onSnooze,
  });

  final ScheduledAlarm alarm;
  final VoidCallback onStop;
  final VoidCallback onSnooze;

  @override
  Widget build(BuildContext context) {
    // Large targets: they are pressed half asleep.
    const shape = StadiumBorder();
    final label = Theme.of(context).textTheme.titleLarge;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _night.logoInk,
            foregroundColor: _night.skyTop,
            minimumSize: const Size.fromHeight(68),
            shape: shape,
            textStyle: label,
          ),
          onPressed: onStop,
          child: Text(alarm.stopLabel),
        ),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: _night.groundInk,
            minimumSize: const Size.fromHeight(60),
            shape: shape,
            side: BorderSide(
              color: _night.groundInk.withValues(alpha: 0.6),
            ),
            textStyle: label,
          ),
          onPressed: onSnooze,
          child: Text(alarm.snoozeLabel),
        ),
      ],
    );
  }
}
