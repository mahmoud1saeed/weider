import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/app_update/data/services/apk_installer_service.dart';
import 'package:weider/features/app_update/data/services/github_update_service.dart';
import 'package:weider/features/app_update/domain/entities/update_check_result.dart';
import 'package:weider/features/app_update/domain/entities/update_info.dart';
import 'package:weider/features/app_update/presentation/controllers/update_state.dart';

class UpdateCubit extends Cubit<UpdateState> {
  UpdateCubit({
    required GitHubUpdateService updateService,
    required ApkInstallerService installerService,
  }) : _updateService = updateService,
       _installerService = installerService,
       super(const UpdateIdle());

  final GitHubUpdateService _updateService;
  final ApkInstallerService _installerService;

  Future<String> getCurrentVersion() => _updateService.getCurrentVersion();

  Future<void> checkForUpdate({bool silent = false}) async {
    if (state is UpdateChecking ||
        state is UpdateDownloading ||
        state is UpdateInstalling) {
      return;
    }

    if (!silent) {
      _safeEmit(const UpdateChecking());
    }

    final result = await _updateService.checkForUpdate(silent: silent);
    switch (result) {
      case UpdateCheckAvailable(:final info):
        _safeEmit(UpdateAvailable(info));
      case UpdateCheckUpToDate(:final currentVersion):
        _safeEmit(silent ? const UpdateIdle() : UpdateUpToDate(currentVersion));
      case UpdateCheckSkipped():
        _safeEmit(const UpdateIdle());
      case UpdateCheckError(:final message):
        _safeEmit(silent ? const UpdateIdle() : UpdateError(message));
    }
  }

  Future<void> downloadAndInstall(UpdateInfo info) async {
    if (state is UpdateDownloading || state is UpdateInstalling) return;

    var lastProgress = -1.0;
    _safeEmit(UpdateDownloading(info: info, progress: 0.0));

    try {
      await _installerService.downloadAndInstall(
        updateInfo: info,
        onProgress: (progress) {
          final clamped = progress.clamp(0.0, 1.0);
          if (clamped == 1.0 || (clamped - lastProgress).abs() >= 0.01) {
            lastProgress = clamped;
            _safeEmit(UpdateDownloading(info: info, progress: clamped));
          }
        },
        onInstalling: () => _safeEmit(UpdateInstalling(info)),
      );
      _safeEmit(const UpdateIdle());
    } on ApkInstallException catch (e) {
      _safeEmit(UpdateError(e.message, info: info));
    } catch (_) {
      _safeEmit(
        UpdateError(
          'حدث خطأ غير متوقع أثناء تحميل أو تثبيت التحديث.',
          info: info,
        ),
      );
    }
  }

  Future<void> skipVersion(String version) async {
    await _updateService.skipVersion(version);
    _safeEmit(const UpdateIdle());
  }

  void dismiss() => _safeEmit(const UpdateIdle());

  void _safeEmit(UpdateState newState) {
    if (!isClosed) emit(newState);
  }
}
