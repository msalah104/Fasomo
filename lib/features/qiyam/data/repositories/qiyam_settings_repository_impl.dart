import 'dart:convert';

import 'package:fasomo/core/alarms/alarm_style_json.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/logging/app_log.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keeps the Qiyam settings in [SharedPreferences] as one JSON value:
/// `{"enabled": true, "minutes": null, "alarm": true, "sound": "bell"}`,
/// where `minutes` is null for the start of the last third.
class QiyamSettingsRepositoryImpl implements QiyamSettingsRepository {
  const new({required this.sharedPreferences});

  static const String storageKey = 'qiyam.settings';

  /// The longest lead time accepted from storage, in minutes.
  static const int maxMinutesBefore = 240;

  final SharedPreferences sharedPreferences;

  @override
  Result<QiyamSettings, StorageFailure> getSettings() {
    final raw = sharedPreferences.get(storageKey);
    if (raw == null) return const Ok(QiyamSettings.defaults);
    if (raw is! String) return const Err(StorageReadFailed(storageKey));
    try {
      return switch (decode(jsonDecode(raw))) {
        final settings? => Ok(settings),
        null => const Err(StorageReadFailed(storageKey)),
      };
    } on FormatException catch (e, st) {
      AppLog.error('qiyam.settings.read', e, st);
      return const Err(StorageReadFailed(storageKey));
    }
  }

  @override
  Future<Result<void, StorageFailure>> saveSettings(
    QiyamSettings settings,
  ) async {
    final encoded = jsonEncode(encode(settings));
    try {
      final saved = await sharedPreferences.setString(storageKey, encoded);
      return saved ? const Ok(null) : const Err(StorageWriteFailed(storageKey));
    } on PlatformException catch (e, st) {
      AppLog.error('qiyam.settings.write', e, st);
      return const Err(StorageWriteFailed(storageKey));
    }
  }

  /// [settings] as the JSON object they are stored and backed up as.
  static Map<String, Object?> encode(QiyamSettings settings) => {
    'enabled': settings.enabled,
    'minutes': settings.minutesBeforeFajr,
    'alarm': settings.alarm.rings,
    'sound': settings.alarm.sound.name,
  };

  /// The settings in [json], or `null` when it is not what [encode] writes.
  static QiyamSettings? decode(Object? json) {
    if (json is! Map<String, Object?>) return null;
    final alarm = AlarmStyleJson.decode(
      rings: json['alarm'],
      sound: json['sound'],
    );
    return switch (json) {
      {'enabled': final bool enabled, 'minutes': final int? minutes}
          when alarm != null && _isLeadTime(minutes) =>
        QiyamSettings(
          enabled: enabled,
          minutesBeforeFajr: minutes,
          alarm: alarm,
        ),
      _ => null,
    };
  }

  static bool _isLeadTime(int? minutes) =>
      minutes == null || (minutes > 0 && minutes <= maxMinutesBefore);
}
