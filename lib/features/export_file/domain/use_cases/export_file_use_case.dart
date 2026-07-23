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

  Future<void> exportCSV() async {
    await _fileRepo.exportZIP(users: await _repo.getUsers());
  }
}
