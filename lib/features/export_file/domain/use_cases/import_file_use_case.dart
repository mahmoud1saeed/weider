import 'package:weider/features/export_file/domain/repos/file_repo_interface.dart';

class ImportFileUseCase {
  final FileRepoInterface _fileRepo;
  ImportFileUseCase({
    required FileRepoInterface fileRepo,
  }) : _fileRepo = fileRepo;

  Future<void> importCSV() async {
    await _fileRepo.importZIP();
  }
}
