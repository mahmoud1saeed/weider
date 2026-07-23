import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weider/features/export_file/services/csv_service.dart';
import 'package:weider/features/export_file/services/share_service.dart';
import 'package:weider/features/export_file/services/zip_service.dart';

import '../../user/data/models/user_model/user_model.dart';
import '../data/data_sources/file_data_source.dart';

class ExportService {
  final ShareService _shareService;
  final ZipService _zipService;
  final CsvService _csvService;
  ExportService({
    required ShareService shareService,
    required ZipService zipService, required CsvService csvService,
  }) : _csvService = csvService, _zipService = zipService,
       _shareService = shareService;

  ///* export csv file with images
  Future<void> exportZIPFile({required List<UserModel> users}) async {
    final tempDir = await getTemporaryDirectory();

    final csvPath = '${tempDir.path}${FilesName.csvUsersFile}';
    final zipPath = '${tempDir.path}${FilesName.zipFile}';

    ///* 1- add Content to csv file
    final usersCSV = await _csvService.addFileContent(csvPath, users);

    ///* get users images
    final List<String?> usersImage = users.map((e) => e.imagePath).toList();

    ///* 2- archive file and images in zip file
    await compute(
      _zipService.prepareZipFiles,
      ZipData(zipPath: zipPath, csvFile: usersCSV, userImages: usersImage),
    );

    ///* 3- share zip file across platforms
    await _shareService.shareFile(zipPath);

    File(csvPath).delete();
    File(zipPath).delete();
  }
}
