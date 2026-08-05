import 'dart:developer';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/core/constants/files_name.dart';
import 'package:weider/core/constants/typedefs/type_defs.dart';
import 'package:weider/core/dtos/extract_data.dart';
import 'package:weider/core/dtos/imported_files.dart';
import 'package:weider/core/helpers/app_logger.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/features/export_file/data/helper/users_from_csv.dart';
import 'package:weider/features/export_file/services/zip_service.dart';
import 'package:weider/features/user/data/data_sources/user_data_source.dart';

import '../../../core/dtos/import_progress.dart';

class ImportService {
  final UserLocalDataSource _userLocalDatasource;

  ImportService(this._userLocalDatasource);

  /// return `temp/import/`
  static Future<Directory> get tempImportDirectory async {
    final documents = await getTemporaryDirectory();

    final tempDirectory = Directory(
      p.join(documents.path, FilesName.importFolder),
    );

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
    await tempDirectory.create(recursive: true);

    return tempDirectory;
  }

  Future<void> importZIPFile({required OnProgress onprogress,required File zipFilePicked,
  }) async {
    // /data/user/0/com.weider.weider/cache/file_picker/1785010921110/weider_exports.zip
    ///* 1- picked zip file

      ///* 2. create temp/import
      final extractDir = await tempImportDirectory;
      try {
        //TODO (kaizen) whole file be in ram so if it will be bigger in future , use stream , input file stream
        ///* 3. extract zip in extractDir
        await compute(
          ZipService.extractZip,
          ExtractData(zipFile: zipFilePicked, extractDir: extractDir),
        );

        final importedFiles = await validate(extractDir);

        await importData(importedFiles: importedFiles, onProgress: onprogress);

        /// from `temp/import/images/`
        /// to   `document/images/`
        // await ImageManager.importImages(importedFiles.imagesDirectory);
      } on AppException catch (_) {
        rethrow;
      } on Exception catch (e) {
        throw e.toAppException();
      } finally {
        await extractDir.delete(recursive: true);
        await zipFilePicked.delete(recursive: true);
      }

      // بعدين
      // await userImporter.importCsv(importFiles.userCSV);

      /*
      extractDir => users.csv, images
      
       */
      /// add data exist in `extractDir` to database
      log('✅ Zip extracted successfully');
   
  }

  ///* zip file picker
  Future<File?> pickZipFile({String? dialogTitle}) async {
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: dialogTitle ?? 'Choose ZIP file',
      type: FileType.custom,
      allowedExtensions: ['zip'],
    );

    if (result != null && result.files.single.path != null) {
      log("Zip file selected successfully");
      return File(result.files.single.path!);
    }
    return null;
  }

  ///* extractDir
  // import/
  // ├── users.csv
  // └── images
  //     ├── ali.jpg
  //     ├── sara.jpg
  //     └── ahmed.jpg

  /// extractedDir = path/import/
  /// after this method
  /// path will contain 'users.csv' and 'images'

  ///- check both of `users.csv` and `images folder` with images
  ///- `return` both of them in `ImportedFiles` object
  Future<ImportedFiles> validate(Directory extractDir) async {
    /// temp/import/ users.csv
    final usersCsv = File(p.join(extractDir.path, FilesName.csvUsersFile));

    /// temp/import/images/
    final imagesDir = Directory(
      p.join(extractDir.path, ImageManager.imagesFolder),
    );

    if (!await usersCsv.exists()) {
      throw Exception('users.csv not found');
    }

    if (!await imagesDir.exists()) {
      throw Exception('images folder not found');
    }

    return ImportedFiles(userCSV: usersCsv, imagesDirectory: imagesDir);
  }

  /// convert csvFile to List\<UserMode>
  ///
  Future<void> importData({
    required ImportedFiles importedFiles,
    required onProgress,
  }) async {
    final importedUsers = await UsersFromCSV.readUsers(importedFiles.userCSV);
    AppLogger.log(
      message: "Successfully convert `csvFile` to `List<userModel>`",
      action: LogAction.success,
    );
    final totalSteps = importedUsers.length * 2;

    var currentStep = 0;
    int userNumber = 0; // userIndex
    for (var user in importedUsers.values) {
      ///1. add userImage file to `document/images`
      if (user.imageName != null && user.imageName!.isNotEmpty) {
        ///- from `temp/import/images/`
        ///- to `document/images/`
        await ImageManager.importImage(
          imageName: user.imageName!,
          sourceDirectory: importedFiles.imagesDirectory,
        );

        AppLogger.log(
          message: "Successfully add `image` in `images Folder`",
          action: LogAction.success,
        );
      }

      currentStep++;

      onProgress(
        ImportProgress(
          message:
              "Importing image of ${user.name}\nComplete ${userNumber + 1}/${importedUsers.length}",
          current: currentStep,
          total: totalSteps,
        ),
      );

      /// Merge user with Hive
      await _userLocalDatasource.storeUser(newUser: user);
      AppLogger.log(
        message: "Successfully add `user` in `hive`",
        action: LogAction.success,
      );
      currentStep++;

      onProgress(
        ImportProgress(
          message:
              "Saving ${user.name}\nComplete${userNumber + 1}/${importedUsers.length}",
          current: currentStep,
          total: totalSteps,
        ),
      );
      userNumber++;
    }
    AppLogger.log(
      message: "Successfully finished stored users and images locally",
      action: LogAction.success,
    );
  }


  

}
