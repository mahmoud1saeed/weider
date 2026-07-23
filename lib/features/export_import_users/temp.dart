
//   String userToCSVRow() {
//   // نحول كل قيمة لنص آمن (بدون null)
//   final imagePathStr = imagePath ?? '';
//   final phoneStr = phone ?? '';
//   final noteStr = note ?? '';
//   final intervalStr = intervalTime?.name ?? '';
//   final startDateStr = startDate.toIso8601String();
//   final endDateStr = endDate.toIso8601String();

//   // نكوّن الصف بصيغة CSV
//   return '$id,$name,$imagePathStr,$startDateStr,$endDateStr,$phoneStr,$intervalStr,$price,$noteStr\n';
// }

// static List<String> _parseCsvRow(String csvRow) {
//   // نحذف أي فراغات زائدة أو new lines
//   csvRow = csvRow.trim();

//   // نقسم حسب الفواصل
//   final values = csvRow.split(',');

//   // نتحقق إن السطر يحتوي على عدد أعمدة كافٍ
//   if (values.length < 9) {
//     throw FormatException('Invalid CSV row: $csvRow');
//   }

//   return values;
// }

// //'id,name,imagePath,startDate,endDate,phone,intervalTime,price,note\n';

// factory UserModel.fromCSVRow(String csvRow) {
//   final values = _parseCsvRow(csvRow);

//   final id = values[0];
//   final name = values[1];
//   final imagePath = values[2].isNotEmpty ? values[2] : null;
//   final startDate = DateTime.parse(values[3]);
//   final endDate = DateTime.parse(values[4]);
//   final phone = values[5].isNotEmpty ? values[5] : null;

//   final intervalStr = values[6];
//   final intervalTime = intervalStr.isNotEmpty
//       ? Intervals.values.firstWhere(
//           (e) => e.name == intervalStr,
//           orElse: () => Intervals.month,
//         )
//       : Intervals.month;

//   final price = double.tryParse(values[7]) ?? 0;
//   final note = values[8].isNotEmpty ? values[8] : null;

//   return UserModel(
//     id: id,
//     name: name,
//     imagePath: imagePath,
//     startDate: startDate,
//     endDate: endDate,
//     phone: phone,
//     intervalTime: intervalTime,
//     price: price,
//     note: note,
//   );
// }

