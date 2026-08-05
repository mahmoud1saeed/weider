import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../core/exceptions.dart';

class UsersFromCSV {
  ///- convert `csvFile` to `List<UserModel>`
static Future<Map<String, UserModel>> readUsers(File userCSV) async {
    try {
      final List<List<dynamic>> rows = await userCSV
          .openRead()
          .transform(utf8.decoder)
          .transform(csv.decoder)
          .toList();

      if (rows.isEmpty) {
        return {};
      }

      final header = rows.first.cast<String>().map((e) => e.trim()).toList();

      final Map<String, UserModel> usersMap = {};

      for (final row in rows.skip(1)) {
        if (row.isEmpty) continue;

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
              SubscriptionModel.fromUserModel(user),
            ],
          );
        }
      }

      return usersMap;
    } on Exception catch (e, s) {
      Error.throwWithStackTrace(e.toAppException(), s);
    }
  }
}
