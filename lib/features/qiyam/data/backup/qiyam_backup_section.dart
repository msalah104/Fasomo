import 'package:fasomo/core/backup/backup_section.dart';
import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/features/qiyam/data/repositories/qiyam_settings_repository_impl.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';

/// The Qiyam settings in a backup, as they are stored:
///
/// ```json
/// "qiyam": {"enabled": true, "minutes": 60, "alarm": true, "sound": "bell"}
/// ```
final class QiyamBackupSection implements BackupSection {
  const new(this.repository);

  final QiyamSettingsRepository repository;

  @override
  String get id => 'qiyam';

  @override
  Set<String> get storageKeys => const {QiyamSettingsRepositoryImpl.storageKey};

  @override
  Result<Map<String, Object?>, BackupFailure> export() =>
      switch (repository.getSettings()) {
        Ok(:final value) => Ok(QiyamSettingsRepositoryImpl.encode(value)),
        Err() => Err(BackupStorageFailed(id)),
      };

  @override
  Result<void, BackupFailure> validate(Map<String, Object?> json) =>
      QiyamSettingsRepositoryImpl.decode(json) == null
      ? Err(BackupMalformed(sectionId: id))
      : const Ok(null);

  @override
  Future<Result<void, BackupFailure>> restore(Map<String, Object?> json) async {
    final settings = QiyamSettingsRepositoryImpl.decode(json);
    if (settings == null) return Err(BackupMalformed(sectionId: id));
    return switch (await repository.saveSettings(settings)) {
      Ok() => const Ok(null),
      Err() => Err(BackupStorageFailed(id)),
    };
  }
}
