import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/sharing_file/data/data_sources/file_data_source.dart';
import 'package:weider/features/sharing_file/domain/repos/file_repo_interface.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/constants/typedefs/type_defs.dart';

class FileRepoImpl extends FileRepoInterface {
  final FileDataSource _dataSource;

  FileRepoImpl({required FileDataSource dataSource}) : _dataSource = dataSource;

  @override
  Future<AppResult> exportZipFile({required List<UserModel> users}) async {
    return await _dataSource.exportZipFile(users: users);
  }

  @override
  Future<AppResult> importZipFile({
    String? sharedFilePath,
    required OnProgress onprogress,
  }) async {
    final res = await _dataSource.importZipFile(
      sharedFilePath: sharedFilePath,
      onprogress: onprogress,
    );

    return res;
  }
}
