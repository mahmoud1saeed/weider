import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/export_file/domain/repos/file_repo_interface.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';


class ExportFileUseCase {
  final UserRepoInterface _repo;
  final FileRepoInterface _fileRepo;
  ExportFileUseCase({
    required UserRepoInterface repo,
    required FileRepoInterface fileRepo,
  }) : _repo = repo,
       _fileRepo = fileRepo;

  Future<AppResult> exportZipFile() async {
    return await _fileRepo.exportZipFile(users: await _repo.getUsers());
  }
}
