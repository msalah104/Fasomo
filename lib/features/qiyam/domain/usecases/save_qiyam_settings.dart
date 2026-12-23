import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';

/// Replaces the Qiyam settings.
class SaveQiyamSettings
    implements UseCase<Future<Result<void, StorageFailure>>, QiyamSettings> {
  const new(this.repository);

  final QiyamSettingsRepository repository;

  @override
  Future<Result<void, StorageFailure>> call(QiyamSettings settings) =>
      repository.saveSettings(settings);
}
