import 'package:csv/csv.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../user/data/models/subscription_model/subscription_model.dart';

class UserToCsvRow {
  static const List<String> _headers = [
    'id',
    'name',
    'imageName',
    'imageUrl',
    'startDate',
    'endDate',
    'phone',
    'intervalTime',
    'price',
    'note',
    'createdAt',
    'updatedAt',
    'isImageUploaded',
    'isUserUploaded',
    'imagePublicId',
    'version',
  ];

  static List<List<dynamic>> _toCSVRows(UserModel user) {
    final rows = <List<dynamic>>[
      [
        user.id,
        user.name,
        user.imageName ?? '',
        user.imagePath ?? '',
        user.startDate.toFullYearMonthDay,
        user.endDate.toFullYearMonthDay,
        user.phone ?? '',
        (user.intervalTime ?? Intervals.month).intervalByMonth,
        user.price,
        user.note ?? '',
        user.createdAt?.toString() ?? '',
        user.updatedAt?.toString() ?? '',
        user.isImageUploaded,
        user.isUserUploaded,
        user.imagePublicId ?? '',
        user.version,
      ],
    ];

    final subscriptions = user.subscriptions;
    if (subscriptions != null && subscriptions.isNotEmpty) {
      for (final sub in subscriptions) {
        rows.add([
          user.id,
          user.name,
          user.imageName ?? '',
          user.imagePath ?? '',
          sub.startDate.toFullYearMonthDay,
          sub.endDate.toFullYearMonthDay,
          user.phone ?? '',
          sub.intervalMonths.intervalByMonth,
          sub.price,
          user.note ?? '',
          user.createdAt?.toString() ?? '',
          user.updatedAt?.toString() ?? '',
          user.isImageUploaded,
          user.isUserUploaded,
          user.imagePublicId ?? '',
          user.version,
        ]);
      }
    }

    return rows;
  }

  ///~ Note: if you change file header , you should change `UserModel.fromCsv` factory
  static String toCSVFile(List<UserModel> users) {
    final rows = <List<dynamic>>[
      _headers,
      for (final user in users) ..._toCSVRows(user),
    ];
    return csv.encode(rows);
  }
}
