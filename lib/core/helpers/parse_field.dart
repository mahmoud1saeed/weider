
// typedef Parser<T> = T Function(dynamic value);

// class CsvParser {
//   static T parseField<T>({
//     required String key,
//     required Parser<T> parser,
//   }) {
//     try {
//       return parser();
//     } catch (e, stackTrace) {
//       Error.throwWithStackTrace(
//         CsvParseException(field: key, value: row[key], row: row, cause: e),
//         stackTrace,
//       );
//     }
//   }
// }
