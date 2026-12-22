import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/exceptions.dart';

class UsersFromCSV {
  static Future<List<List<dynamic>>> _extractRows(File userCSV) async {
    try {
      final List<List<dynamic>> rows = await userCSV
          .openRead()
          .transform(utf8.decoder)
          .transform(csv.decoder)
          .toList();

      if (rows.isEmpty) {
        return [];
      }

      return rows;
    } on Object catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    }
  }

  ///TODO (kaizen) in the next version return the valid and rows error in seperated
  ///- convert `csvFile` to `Map<userId, UserModel>`
  static Future<Map<String, UserModel>> readUsers(File userCSV) async {
    final rows = await _extractRows(userCSV);
    if (rows.isEmpty) {
      return {};
    }
    final header = rows.first.map((e) => e.toString().trim()).toList();

    final Map<String, UserModel> usersMap = {};

    for (final row in rows.skip(1)) {
      if (row.isEmpty) continue;

      /// write as Map <userId, user> to prevent user duplication and also add subscriptions of user to it
      final map = <String, dynamic>{};

      for (var i = 0; i < header.length && i < row.length; i++) {
        final value = row[i];
        map[header[i]] = value is String ? value.trim() : value;
      }

      final user = UserModel.fromCsv(map);

      final existingUser = usersMap[user.id];

      if (existingUser == null) {
        usersMap[user.id] = user;
      } else {
        usersMap[user.id] = existingUser.copyWith(
          subscriptions: [
            ...existingUser.subscriptions ?? [],
            user.toSubscription,
          ],
        );
      }
    }
    return usersMap;
  }
}
