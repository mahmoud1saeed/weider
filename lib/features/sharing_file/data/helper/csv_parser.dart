import 'package:weider/core/exceptions.dart';

import '../../../../core/constants/intervals/intervals.dart';

class CsvParser {
  static String parseString(dynamic value, {required String fieldName}) {
    if (value == null || value.toString().trim().isEmpty) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value = null",
      );
    }

    return value.toString().trim();
  }

  static double parseDouble(dynamic value, {required String fieldName}) {
    if (value == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value = null",
      );
    }
    final parsed = double.tryParse(value.toString());
    if (parsed == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value is not double value",
      );
    }
    return parsed;
  }

  static DateTime parseDateTime(dynamic value, {required String fieldName}) {
    if (value == null) throw FormatException('الحقل $fieldName غير موجود.');
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) {
      throw FormatException('الحقل $fieldName يحتوي على تاريخ غير صالحة.');
    }
    return parsed;
  }

  static Intervals parseInterval(dynamic value, {required String fieldName}) {
    if (value == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value = null",
      );
    }
    final intValue = int.tryParse(value.toString());
    if (intValue == null) {
      throw FormatException('حقل intervalTime يجب أن يكون رقماً صحيحاً.');
    }

    final match = Intervals.values.firstWhere(
      (element) => element.intervalByMonth == intValue,
      orElse: () => throw FieldException(
        field: fieldName,
        value: value,
        cause: "No interval in enum like that",
      ),
    );

    return match;
  }

    static bool parseBool(dynamic value, {required String fieldName}) {
    if (value == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value = null",
      );
    }
    final parsed = bool.tryParse(value.toString());
    if (parsed == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value is not bool value",
      );
    }
    return parsed;
  }

    static int parseInt(dynamic value, {required String fieldName}) {
    if (value == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value = null",
      );
    }
    final parsed = int.tryParse(value.toString());
    if (parsed == null) {
      throw FieldException(
        field: fieldName,
        value: value,
        cause: "value is not double value",
      );
    }
    return parsed;
  }
}
