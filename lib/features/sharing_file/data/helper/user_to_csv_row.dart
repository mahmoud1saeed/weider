import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../user/data/models/subscription_model/subscription_model.dart';

class UserToCsvRow {
  static String _toCSVRows(UserModel user) {
    final StringBuffer userString = StringBuffer();
    userString.writeln(
      '${user.id}, ${user.name}, ${user.imageName ?? ''}, ${user.imagePath ?? ''}, ${user.startDate.toFullYearMonthDay}, ${user.endDate.toFullYearMonthDay}, ${user.phone}, ${user.intervalTime!.intervalByMonth}, ${user.price}, ${user.note}, ${user.createdAt}, ${user.updatedAt},  ${user.isImageUploaded}, ${user.isUserUploaded}, ${user.imagePublicId}, ${user.version}',
    );
    if (user.subscriptions != null && user.subscriptions!.isNotEmpty) {
      for (var sub in user.subscriptions!) {
        userString.writeln(
          "${user.id}, ${user.name}, ${user.imageName ?? ''}, ${user.imagePath ?? ''}, ${sub.startDate.toFullYearMonthDay}, ${sub.endDate.toFullYearMonthDay}, ${user.phone}, ${sub.intervalMonths.intervalByMonth}, ${sub.price}, ${user.note}, ${user.createdAt}, ${user.updatedAt}, ${user.isImageUploaded}, ${user.isUserUploaded}, ${user.imagePublicId}, ${user.version}",
        );
      }
    }
    return userString.toString();
  }

  ///~ Note: if you change file header , you should change `UserModel.fromCsv` factory
  static String toCSVFile(List<UserModel> users) {
    var fileHeader =
        'id, name, imageName, imageUrl, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt, isImageUploaded, isUserUploaded, imagePublicId, version';

    // v 1.1.0+5
    // 'id, name, imageName, imageUrl, startDate, endDate, phone, intervalTime, price, note, createdAt, updatedAt';

    final buffer = StringBuffer();
    buffer.writeln(fileHeader);

    for (var user in users) {
      buffer.write(_toCSVRows(user));
    }

    return buffer.toString();
  }
}
