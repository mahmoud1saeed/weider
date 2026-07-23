import 'package:weider/core/extension/extension_on_date_time.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

class UserToCsvRow {
  /// return only imageName
  static String imageName(String? imagePath) {
    return imagePath?.split('/').last??"";
  }

  static String _toCSVRows(UserModel user) {
    final StringBuffer userString = StringBuffer();
    userString.writeln(
      '${user.id}, ${user.name}, ${imageName(user.imagePath)}, ${user.startDate.toFullYearMonthDay}, ${user.endDate.toFullYearMonthDay}, ${user.phone}, ${user.intervalTime!.intervalByMonth}, ${user.price}, ${user.note}',
    );
    if (user.subscriptions != null && user.subscriptions!.isNotEmpty) {
      for (var sub in user.subscriptions!) {
        userString.writeln(
          "${user.id}, ${user.name}, ${imageName(user.imagePath)}, ${sub.startDate.toFullYearMonthDay}, ${sub.endDate.toFullYearMonthDay}, ${user.phone}, ${sub.plan.intervalByMonth}, ${sub.price}, ,",
        );
      }
    }

    return userString.toString();
  }

  static String toCSVFile(List<UserModel> users) {
    final buffer = StringBuffer();
    buffer.writeln(
      'id, name, imagePath, startDate, endDate, phone, intervalTime, price, note',
    );

    for (var user in users) {
      buffer.write(UserToCsvRow._toCSVRows(user));
    }

    return buffer.toString();
  }
}
