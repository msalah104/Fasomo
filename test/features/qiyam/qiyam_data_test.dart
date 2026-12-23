import 'dart:convert';

import 'package:fasomo/core/alarms/alarm_style.dart';
import 'package:fasomo/core/calendar/calendar_days.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/location/city_catalog.dart';
import 'package:fasomo/core/location/geo_point.dart';
import 'package:fasomo/core/notifications/reminder_occurrence.dart';
import 'package:fasomo/core/prayer/night.dart';
import 'package:fasomo/core/prayer/prayer_settings.dart';
import 'package:fasomo/features/qiyam/data/backup/qiyam_backup_section.dart';
import 'package:fasomo/features/qiyam/data/repositories/qiyam_settings_repository_impl.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/qiyam_reminder_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_location_repository.dart';
import '../../helpers/fake_prayer_settings_repository.dart';

void main() {
  const custom = QiyamSettings(
    enabled: true,
    minutesBeforeFajr: 90,
    alarm: AlarmStyle(rings: false, sound: AlarmSound.gentle),
  );

  Future<QiyamSettingsRepositoryImpl> repository([String? stored]) async {
    SharedPreferences.setMockInitialValues({
      QiyamSettingsRepositoryImpl.storageKey: ?stored,
    });
    return QiyamSettingsRepositoryImpl(
      sharedPreferences: await SharedPreferences.getInstance(),
    );
  }

  QiyamSettings read(QiyamSettingsRepositoryImpl repo) =>
      (repo.getSettings() as Ok<QiyamSettings, StorageFailure>).value;

  group('storage', () {
    test('off by default, at the last third, as an alarm', () async {
      final settings = read(await repository());
      expect(settings.enabled, isFalse);
      expect(settings.isLastThird, isTrue);
      expect(settings.alarm.rings, isTrue);
    });

    test('round-trips every field', () async {
      final repo = await repository();
      await repo.saveSettings(custom);
      expect(read(repo), custom);
      await repo.saveSettings(custom.withMinutesBeforeFajr(null));
      expect(read(repo).isLastThird, isTrue);
    });

    for (final raw in [
      'not json',
      '[]',
      jsonEncode({'enabled': true}),
      jsonEncode({'enabled': true, 'minutes': 0}),
      jsonEncode({'enabled': true, 'minutes': 999}),
      jsonEncode({'enabled': true, 'minutes': null, 'sound': 'horn'}),
    ]) {
      test('unreadable: $raw', () async {
        expect(
          (await repository(raw)).getSettings(),
          isA<Err<QiyamSettings, StorageFailure>>(),
        );
      });
    }
  });

  group('backup', () {
    test('restores what it exported', () async {
      final repo = await repository();
      await repo.saveSettings(custom);
      final exported =
          (QiyamBackupSection(repo).export()
                  as Ok<Map<String, Object?>, BackupFailure>)
              .value;

      final other = await repository();
      final section = QiyamBackupSection(other);
      expect(section.validate(exported), isA<Ok<void, BackupFailure>>());
      await section.restore(exported);
      expect(read(other), custom);
    });

    test('refuses a damaged one without writing', () async {
      final repo = await repository();
      final section = QiyamBackupSection(repo);
      const damaged = {'enabled': 'yes', 'minutes': null};
      expect(section.validate(damaged), isA<Err<void, BackupFailure>>());
      expect(await section.restore(damaged), isA<Err<void, BackupFailure>>());
      expect(read(repo), QiyamSettings.defaults);
    });
  });

  group('QiyamReminderSource', () {
    final cairo = GeoPoint.fromCity(CityCatalog.byId('EG:Cairo')!);

    Future<List<QiyamOccurrence>> occurrences(
      QiyamSettings settings, {
      int days = 60,
    }) async {
      final repo = await repository();
      await repo.saveSettings(settings);
      final source = QiyamReminderSource(
        settings: repo,
        prayerSettings: FakePrayerSettingsRepository(),
        locationRepository: FakeLocationRepository(cairo),
      );
      return switch (source.occurrences(
        today: DateTime(2026, 11),
        horizonDays: days,
      )) {
        Ok(:final value) => value.cast<QiyamOccurrence>(),
        Err(:final failure) => fail('unexpected $failure'),
      };
    }

    Night nightOf(int day) => Night.endingOn(
      DateTime(2026, 11, day),
      PrayerSettings.defaults,
      cairo,
    )!;

    test('nothing until it is switched on', () async {
      expect(await occurrences(QiyamSettings.defaults), isEmpty);
    });

    test('every night, outside Ramadan too', () async {
      final result = await occurrences(const QiyamSettings(enabled: true));
      expect(result, hasLength(60));
      expect(
        result.map((o) => CalendarDays.dateOnly(o.fajr)).toSet(),
        hasLength(60),
      );
    });

    test('at the last third, or the chosen time before Fajr', () async {
      final third = await occurrences(
        const QiyamSettings(enabled: true),
        days: 1,
      );
      expect(third.single.fireAt, nightOf(1).lastThird.toLocal());
      expect(third.single.isLastThird, isTrue);

      final before = await occurrences(custom, days: 1);
      expect(
        before.single.fireAt,
        nightOf(1).fajr.subtract(const Duration(minutes: 90)).toLocal(),
      );
      expect(before.single.style, custom.alarm);
    });
  });
}
