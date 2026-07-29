import 'dart:io';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:weider/core/managers/hive_manager.dart';

import '../../../features/user/data/models/user_model/user_model.dart';
import '../../managers/image_manager.dart';

class MigrationV1 {
  MigrationV1._();

  /*

1. Get the images directory.
2. Check whether the user has an old image path.
3. Verify that the image file exists.
4. Extract the image name from the old path.
5. Build the new image path inside `images` directory.
6. If the image does not already exist in the new location:
  6.1 Try to move the file (rename).
  6.2 If moving fails, copy the file and delete the old one.
7. Update the user:
  - imagePath = null
  - imageName = extracted image name
  - createdAt = startDate
  - updatedAt = startDate
8. Save the updated user.
 */
  static Future<void> run() async {
    final box = Hive.box<UserModel>(Boxes.users.name);

    final imagesDirectory = ImageManager.imagesDirectory;

    for (final user in box.values) {
      if (user.imagePath == null) {
        final updatedUser = user.copyWith(
          createdAt: user.startDate,
          updatedAt: user.startDate,
        );
        await box.put(updatedUser.id, updatedUser);

        continue;
      }
      final oldFile = File(user.imagePath!);

      if (!await ImageManager.existsPath(oldFile.path)) {
        continue;
      }

      final imageName = ImageManager.getImageName(oldFile.path);

      final newPath = p.join(imagesDirectory.path, imageName);

      await ImageManager.move(from: oldFile.path, to: newPath);

      final updatedUser = user.copyWith(
        imagePath: null,
        imageName: imageName,
        createdAt: user.startDate,
        updatedAt: user.startDate,
      );

      await box.put(updatedUser.id, updatedUser);
    }
  }
}
