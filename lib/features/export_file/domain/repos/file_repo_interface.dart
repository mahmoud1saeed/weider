import 'package:weider/features/user/data/models/user_model/user_model.dart';

abstract class FileRepoInterface {
  Future<void> exportZIP({required List<UserModel> users});
  
  Future <void> importZIP();
}
