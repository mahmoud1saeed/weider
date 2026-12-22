import 'package:weider/features/app_update/domain/entities/update_info.dart';

sealed class UpdateCheckResult {
  const UpdateCheckResult();
}

final class UpdateCheckAvailable extends UpdateCheckResult {
  const UpdateCheckAvailable(this.info);

  final UpdateInfo info;
}

final class UpdateCheckUpToDate extends UpdateCheckResult {
  const UpdateCheckUpToDate(this.currentVersion);

  final String currentVersion;
}

final class UpdateCheckSkipped extends UpdateCheckResult {
  const UpdateCheckSkipped();
}

final class UpdateCheckError extends UpdateCheckResult {
  const UpdateCheckError(this.message);

  final String message;
}
