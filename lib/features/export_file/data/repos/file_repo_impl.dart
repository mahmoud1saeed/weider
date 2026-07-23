import 'package:weider/features/export_file/data/data_sources/file_data_source.dart';
import 'package:weider/features/export_file/domain/repos/file_repo_interface.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class FileRepoImpl extends FileRepoInterface {
  final FileDataSource _dataSource;

  FileRepoImpl({required FileDataSource dataSource}) : _dataSource = dataSource;

  @override
  Future<void> exportZIP({required List<UserModel> users}) async {
    await _dataSource.exportUsers(users: users);
  }

  @override
  Future<void> importZIP() async {
    await _dataSource.importUsers();
  }
}
