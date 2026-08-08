// import 'package:uuid/uuid.dart';

// import '../../../../core/constants/intervals/intervals.dart';
// import '../../../../core/utils/end_date_calc.dart';

// class UserEntity {
//   final String id;

//   final String? imagePath;

//   final String name;

//   final DateTime startDate;

//   final DateTime endDate;

//   final String? phone;

//   final Intervals? intervalTime;

//   final double price;

//   final String? note;

//   UserEntity({
//     required this.id,
//     this.imagePath,
//     required this.name,
//     required this.startDate,
//     required this.endDate,
//     this.phone,
//     this.intervalTime,
//     required this.price,
//     this.note,
//   });

//   factory UserEntity.create({
//     required String name,
//     String? imagePath,
//     required DateTime startDate,
//     required String? phone,
//     required Intervals intervalTime,
//     required double price,
//     String? note,
//   }) {
//     return UserEntity(
//       id: Uuid().v1(),
//       name: name,
//       startDate: startDate,
//       endDate: calcSubscriptonEndDate(startDate, intervalTime),
//       imagePath: imagePath,
//       phone: phone,
//       intervalTime: intervalTime,
//       price: price,
//       note: note,
//     );
//   }

//   factory UserEntity.mock() {
//     return UserEntity(
//       id: "123",
//       name: "محمود سعيد سالم",
//       startDate: DateTime.now(),
//       endDate: DateTime.now().add(Duration(days: 30)),
//       phone: "01552483586",
//       intervalTime: Intervals.threeMonth,
//       price: 200,
//       note: "فاضل عليه 20 جنيه",
//     );
//   }
// }
