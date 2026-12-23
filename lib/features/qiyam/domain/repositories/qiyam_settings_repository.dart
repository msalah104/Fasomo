import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';

/// The Qiyam settings: the single place they are read and saved.
abstract interface class QiyamSettingsRepository {
  /// The saved settings, or [QiyamSettings.defaults] when none are.
  Result<QiyamSettings, StorageFailure> getSettings();

  Future<Result<void, StorageFailure>> saveSettings(QiyamSettings settings);
}
