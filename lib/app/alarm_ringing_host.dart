import 'dart:async';

import 'package:clock/clock.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/features/alarms/presentation/pages/alarm_ringing_page.dart';
import 'package:flutter/material.dart';

/// Shows the ringing screen over the whole app, the splash included, while
/// an alarm the app was opened for rings.
class AlarmRingingHost extends StatefulWidget {
  const new({required this.alarms, required this.child, super.key});

  final RingingAlarms alarms;
  final Widget child;

  @override
  State<AlarmRingingHost> createState() => _AlarmRingingHostState();
}

class _AlarmRingingHostState extends State<AlarmRingingHost> {
  late final StreamSubscription<ScheduledAlarm> _opened;
  ScheduledAlarm? _ringing;

  /// Closes the screen when the alarm gives up by itself.
  Timer? _end;

  @override
  void initState() {
    super.initState();
    _opened = widget.alarms.opened.listen(_show);
    unawaited(_showLaunchAlarm());
  }

  Future<void> _showLaunchAlarm() async {
    if (await widget.alarms.launchAlarm() case final alarm?) _show(alarm);
  }

  void _show(ScheduledAlarm alarm) {
    final left = alarm.ringAt
        .add(ScheduledAlarm.ringsFor)
        .difference(clock.now());
    if (!mounted || left.isNegative) return;
    _end?.cancel();
    // `stop` also takes the app back off the lock screen.
    _end = Timer(left, () => _finish(widget.alarms.stop));
    setState(() => _ringing = alarm);
  }

  void _finish(Future<void> Function(ScheduledAlarm alarm) end) {
    final alarm = _ringing;
    if (alarm == null) return;
    _end?.cancel();
    setState(() => _ringing = null);
    unawaited(end(alarm));
  }

  @override
  void dispose() {
    _end?.cancel();
    unawaited(_opened.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ringing = _ringing;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(excluding: ringing != null, child: widget.child),
        if (ringing != null)
          AlarmRingingPage(
            alarm: ringing,
            onStop: () => _finish(widget.alarms.stop),
            onSnooze: () => _finish(widget.alarms.snooze),
          ),
      ],
    );
  }
}
