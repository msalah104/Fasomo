import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/prayer_times.dart';
import 'package:fasomo/core/presentation/prayer_text.dart';
import 'package:fasomo/core/theme/app_colors.dart';
import 'package:fasomo/core/theme/app_shapes.dart';
import 'package:fasomo/core/theme/sky_cycle.dart';
import 'package:fasomo/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// A [night] from Maghrib to Fajr in thirds, with a marker at the time the
/// user is woken. It reads from the start side, so right to left in Arabic.
class NightBar extends StatelessWidget {
  const new({
    required this.night,
    required this.at,
    required this.rings,
    this.highlightsLastThird = false,
    super.key,
  });

  final Night night;

  /// When the user is woken, within [night].
  final DateTime at;

  /// Whether that is an alarm.
  final bool rings;
  final bool highlightsLastThird;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: AppColors.of(context).onSurfaceMuted,
    );
    final use24HourClock = MediaQuery.alwaysUse24HourFormatOf(context);
    String time(DateTime time) =>
        localization.prayerTime(time, use24HourClock: use24HourClock);
    final position =
        at.difference(night.maghrib).inSeconds / night.length.inSeconds;
    final alignment = AlignmentDirectional(
      position.clamp(0.0, 1.0) * 2 - 1,
      0,
    );
    return Semantics(
      label: localization.nightBarSpoken(
        time(night.maghrib),
        time(night.fajr),
        time(at),
      ),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: alignment,
            child: _MarkerLabel(
              text: rings
                  ? localization.nightBarRings(time(at))
                  : localization.nightBarNotifies(time(at)),
            ),
          ),
          _Thirds(alignment: alignment, highlightsLast: highlightsLastThird),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (prayer, at) in [
                (Prayer.maghrib, night.maghrib),
                (Prayer.fajr, night.fajr),
              ])
                Flexible(
                  child: Text(
                    localization.prayerAt(
                      localization.prayerName(prayer),
                      time(at),
                    ),
                    style: style,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MarkerLabel extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: colors.onSurface,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: colors.surface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _Thirds extends StatelessWidget {
  const new({required this.alignment, required this.highlightsLast});

  final AlignmentGeometry alignment;
  final bool highlightsLast;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final fills = [
      SkyCycle.night.middle,
      SkyCycle.night.horizon,
      if (highlightsLast) SkyCycle.sunHigh else SkyCycle.dusk.top,
    ];
    return SizedBox(
      height: 40,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              // The parts have no child to give them a height.
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 2,
              children: [
                for (final fill in fills)
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: AppShapes.of(context).smallRadius / 2,
                        border: Border.all(color: colors.hairline),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Align(
            alignment: alignment,
            child: ColoredBox(
              color: colors.onSurface,
              child: const SizedBox(width: 3, height: 40),
            ),
          ),
        ],
      ),
    );
  }
}
