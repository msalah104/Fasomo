import 'package:fasomo/core/error/failures.dart';
import 'package:fasomo/core/error/result.dart';
import 'package:fasomo/core/usecases/usecase.dart';
import 'package:fasomo/features/qiyam/domain/entities/qiyam_settings.dart';
import 'package:fasomo/features/qiyam/domain/repositories/qiyam_settings_repository.dart';

/// The saved Qiyam settings, or the defaults.
class GetQiyamSettings
    implements UseCase<Result<QiyamSettings, StorageFailure>, NoParams> {
  const new(this.repository);

  final QiyamSettingsRepository repository;

  @override
  Result<QiyamSettings, StorageFailure> call(NoParams params) =>
      repository.getSettings();
}
