import 'package:fasomo/core/alarms/alarm_access.dart';
import 'package:fasomo/core/alarms/alarm_gateway.dart';
import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/alarms/scheduled_alarm.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/logging/app_log.dart';
import 'package:fasomo/core/services/notifications/notification_tone_channel.dart';
import 'package:fasomo/native/alarm_channel.dart';
import 'package:flutter/services.dart';

/// iPhone and iPad alarms, through Apple's AlarmKit (iOS 26 and later). The
/// system draws the ringing screen and handles Stop and Snooze.
class AlarmKitGateway implements AlarmGateway, AlarmAccessGateway {
  const new([this._channel = const AlarmChannel()]);

  final AlarmChannel _channel;

  @override
  Future<AlarmAccess> read() => _access(_channel.permission);

  @override
  Future<AlarmAccess> requestAlarms() async {
    final current = await read();
    if (current.permission != AlarmPermission.refused) {
      return await _access(_channel.requestPermission);
    }
    // iOS asks only once; after a refusal only Settings can change it.
    try {
      await _channel.openSettings();
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.openSettings', e, st);
    }
    return current;
  }

  @override
  Future<AlarmAccess> requestLockScreen() => read();

  @override
  Future<Result<void, NotificationFailure>> schedule(ScheduledAlarm alarm) =>
      _guard(
        'schedule',
        () => _channel.schedule(
          id: alarm.id,
          ringAtMillis: alarm.ringAt.millisecondsSinceEpoch,
          title: alarm.title,
          snoozeLabel: alarm.snoozeLabel,
          stopLabel: alarm.stopLabel,
          snoozeSeconds: ScheduledAlarm.snoozeDuration.inSeconds,
          origin: alarm.origin.name,
          sound: soundFile(alarm.sound),
        ),
      );

  @override
  Future<Result<void, NotificationFailure>> cancel(int id) =>
      _guard('cancel', () => _channel.cancel(id));

  @override
  Future<Result<Set<int>, NotificationFailure>> getPending() async {
    try {
      return Ok(await _channel.pending());
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.pending', e, st);
      return const Err(NotificationPlatformFailed('alarms.pending'));
    }
  }

  /// The file in the app bundle, or `null` for the system's alarm sound.
  static String? soundFile(AlarmSound sound) => switch (sound.tone) {
    final tone? => NotificationToneChannel.of(tone).iosSound,
    null => null,
  };

  static Future<AlarmAccess> _access(Future<String?> Function() call) async {
    try {
      return AlarmAccess(
        permission: switch (await call()) {
          'authorized' => AlarmPermission.allowed,
          'notDetermined' => AlarmPermission.notAllowed,
          'denied' => AlarmPermission.refused,
          _ => AlarmPermission.unsupported,
        },
      );
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.permission', e, st);
      return const AlarmAccess(permission: AlarmPermission.notAllowed);
    }
  }

  static Future<Result<void, NotificationFailure>> _guard(
    String operation,
    Future<void> Function() call,
  ) async {
    try {
      await call();
      return const Ok(null);
    } on PlatformException catch (e, st) {
      AppLog.error('alarms.$operation', e, st);
      return Err(NotificationPlatformFailed('alarms.$operation'));
    }
  }
}
