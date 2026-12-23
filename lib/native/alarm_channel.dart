import 'package:flutter/services.dart';

/// The alarm calls no plugin covers. The other side is `AlarmChannel.kt` on
/// Android and `AlarmBridge.swift` on iOS; the names and the argument keys
/// are one contract, so change all of them together.
class AlarmChannel {
  const new([this._channel = const MethodChannel(name)]);

  static const String name = 'app.fasomo/alarms';

  final MethodChannel _channel;

  /// Android: whether a ringing alarm may cover the lock screen.
  Future<bool> canUseFullScreenIntent() async =>
      await _channel.invokeMethod<bool>('canUseFullScreenIntent') ?? false;

  /// Android: takes the app back off the lock screen once an alarm ends.
  Future<void> endRinging() => _channel.invokeMethod<void>('endRinging');

  /// iOS: `unsupported`, `notDetermined`, `denied` or `authorized`.
  Future<String?> permission() => _channel.invokeMethod<String>('permission');

  /// iOS: shows the system's question; the answer as in [permission].
  Future<String?> requestPermission() =>
      _channel.invokeMethod<String>('requestPermission');

  /// iOS: opens the app's page in the Settings app.
  Future<void> openSettings() => _channel.invokeMethod<void>('openSettings');

  /// iOS: sets an alarm.
  Future<void> schedule({
    required int id,
    required int ringAtMillis,
    required String title,
    required String snoozeLabel,
    required String stopLabel,
    required int snoozeSeconds,
    required String origin,
    required String? sound,
  }) => _channel.invokeMethod<void>('schedule', {
    'id': id,
    'ringAt': ringAtMillis,
    'title': title,
    'snoozeLabel': snoozeLabel,
    'stopLabel': stopLabel,
    'snoozeSeconds': snoozeSeconds,
    'origin': origin,
    'sound': sound,
  });

  /// iOS: cancels an alarm from the settings.
  Future<void> cancel(int id) => _channel.invokeMethod<void>('cancel', id);

  /// iOS: ids of the alarms from the settings that haven't rung yet.
  Future<Set<int>> pending() async =>
      (await _channel.invokeListMethod<int>('pending') ?? const []).toSet();
}
