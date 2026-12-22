import 'package:fpdart/fpdart.dart';
import 'package:weider/core/apis_helper/errors/app_error_model.dart';
import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/sharing_file/domain/repos/file_repo_interface.dart';
import 'package:weider/features/user/domain/repo_interface/user_repo_interface.dart';

import '../../../user/data/models/user_model/user_model.dart';

class ExportFileUseCase {
  final UserRepoInterface _repo;
  final FileRepoInterface _fileRepo;
  ExportFileUseCase({
    required UserRepoInterface repo,
    required FileRepoInterface fileRepo,
  }) : _repo = repo,
       _fileRepo = fileRepo;

  Future<AppResult> exportZipFile() async {
    final Either<AppErrorModel, List<UserModel>> users = await _repo.getUsers();
    return users.match(
      (e) => Failed(exception: e),
      (data) async => await _fileRepo.exportZipFile(users: data),
    );
  }
}
