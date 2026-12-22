import 'package:weider/features/app_update/domain/entities/update_info.dart';

sealed class UpdateState {
  const UpdateState();
}

final class UpdateIdle extends UpdateState {
  const UpdateIdle();
}

final class UpdateChecking extends UpdateState {
  const UpdateChecking();
}

final class UpdateAvailable extends UpdateState {
  const UpdateAvailable(this.info);

  final UpdateInfo info;
}

final class UpdateUpToDate extends UpdateState {
  const UpdateUpToDate(this.currentVersion);

  final String currentVersion;
}

final class UpdateDownloading extends UpdateState {
  const UpdateDownloading({required this.info, required this.progress});

  final UpdateInfo info;
  final double progress;
}

final class UpdateInstalling extends UpdateState {
  const UpdateInstalling(this.info);

  final UpdateInfo info;
}

final class UpdateError extends UpdateState {
  const UpdateError(this.message, {this.info});

  final String message;
  final UpdateInfo? info;
}
