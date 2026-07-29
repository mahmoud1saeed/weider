import 'dart:developer';

import 'package:weider/core/managers/shared_pref_manager.dart';

import 'migration_v1.dart';

abstract final class MigrationService {
  MigrationService._();

  static Future<void> migrate() async {
    if (!((await SharedPrefManager.getMigrationV1()) ?? false)) {
      await MigrationV1.run();
      await SharedPrefManager.setMigrationV1(true);
      log(
        "move image to images folder && change imageName instead of imagePath",
      );
      log("✔️ Migration V1 completed sucessfully");
    }
  }
}
