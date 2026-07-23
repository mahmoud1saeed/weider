// // import 'package:qr_flutter/qr_flutter.dart';
// import 'package:flutter/material.dart';
// import 'package:network_info_plus/network_info_plus.dart';
// import 'package:qr_flutter/qr_flutter.dart';
// import 'package:shelf/shelf.dart';
// import 'package:shelf/shelf_io.dart' as io;
// import 'package:weider/core/theme/app_colors.dart';

// class LocalServerPage extends StatefulWidget {
//   const LocalServerPage({super.key});

//   @override
//   State<LocalServerPage> createState() => _LocalServerPageState();
// }

// class _LocalServerPageState extends State<LocalServerPage> {
//   String? serverUrl;

//   @override
//   void initState() {
//     super.initState();
//     startServer();
//   }

//   // Future<void> startServer() async {
//   //   Response handler(Request req) => Response.ok("Ok man");

//   //   final server = await io.serve(handler, InternetAddress.anyIPv4, 8080);

//   //   print("Open server on ${InternetAddress.anyIPv4}:8080");
//   //   serverUrl = "http://$ip:8080/${file.uri.pathSegments.last}";
//   // }

//   Future<void> startServer() async {
//     // معرفة عنوان IP للجهاز على الشبكة
//     final info = NetworkInfo();
//     final ip = await info.getWifiIP();
//     // final directory = await getApplicationDocumentsDirectory();
//     // مسار الملف اللي عايز تشاركه
//     // final file = File("${directory.path}/myFile.csv");

//     // السيرفر المحلي
//     // final handler = createStaticHandler(
//     //   file.parent.path,
//     //   defaultDocument: file.path.split('/').last,
//     // );
//     final handler = Pipeline().addMiddleware(logRequests()).addHandler((Request req) => Response.ok("Thanks for entered"));
//     final server = await io.serve(handler, ip!, 8080);

//     setState(() {
//       serverUrl = 'http://${server.address.host}:${server.port}';
//     });

//     print('Server running on $serverUrl');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: AppBar(title: Text("Share via QR")),
//       body: Center(
//         child: serverUrl == null
//             ? CircularProgressIndicator()
//             : Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Text(
//                     "Scan this QR to download file:",
//                     style: TextStyle(color: AppColors.accentLight),
//                   ),
//                   SizedBox(height: 16),
//                   QrImageView(data: serverUrl!, size: 200),
//                   SizedBox(height: 8),
//                   SelectableText(
//                     serverUrl!,
//                     style: TextStyle(color: AppColors.accentLight),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }
