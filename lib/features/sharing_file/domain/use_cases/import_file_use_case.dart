import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/sharing_file/domain/repos/file_repo_interface.dart';

import '../../../../core/constants/typedefs/type_defs.dart';

class ImportFileUseCase {
  final FileRepoInterface _fileRepo;
  ImportFileUseCase({required FileRepoInterface fileRepo})
    : _fileRepo = fileRepo;

  Future<AppResult> importZipFile({
    String? sharedFilePath,
    required OnProgress onprogress,
  }) async {
    return await _fileRepo.importZipFile(
      sharedFilePath: sharedFilePath,
      onprogress: onprogress,
    );
  }
}
