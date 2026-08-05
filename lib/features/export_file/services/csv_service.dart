import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../data/helper/user_to_csv_row.dart';

class CsvService {
    ///* create a `csv` file with `content`
  ///* add `header` of content & `users` data
  Future<File> addFileContent(String csvPath, List<UserModel> users) async {
    final String content = UserToCsvRow.toCSVFile(users);
    final File file = File(csvPath,);
    await file.writeAsString(content, flush: true, encoding: utf8);
    log('1- ✅ content added successfully at file in ${file.path}');
    return file;
  }

  
}