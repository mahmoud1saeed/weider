import 'dart:developer';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:weider/features/export_file/data/helper/user_to_csv_row.dart';

import '../data/data_sources/file_data_source.dart';

class ZipService {

   ///* add users.csv to zip file
  ///* get all images and add it in `images` directory then in zip file
  Future<void> prepareZipFiles(ZipData zipData) async {
    final encoder = ZipFileEncoder()..create(zipData.zipPath);

    /// add csv file to Zip
    await encoder.addFile(zipData.csvFile);

    for (var userImage in zipData.userImages) {
      if (userImage != null && await File(userImage).exists()) {
        // final compressed = await FileDataSource._compressImage({
        //   "file": File(imagePath),
        //   "dir": dir,
        // });

        // zipData.imagesDir.
        await encoder.addFile(
          File(userImage),
          "images/${UserToCsvRow.imageName(userImage)}",
        );
      }
    }

    await encoder.close();
    log('2- ✅ Files zipped successfully at ${zipData.zipPath}');
  }
}