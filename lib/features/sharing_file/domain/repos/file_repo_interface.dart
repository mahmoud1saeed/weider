import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/constants/typedefs/type_defs.dart';

abstract class FileRepoInterface {
  Future<AppResult> exportZipFile({required List<UserModel> users});

  Future<AppResult> importZipFile({
    String? sharedFilePath,
    required OnProgress onprogress,
  });
}
