// import 'dart:developer';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:weider/features/sharing_file//data/data_sources/file_data_source.dart';
// import 'package:weider/features/sharing_file//presentation/widgets/export_icon_button.dart';
// import 'package:weider/features/sharing_file//presentation/widgets/import_icon_button.dart';

// class Test extends StatelessWidget {
//   const Test({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(),
//       body: Row(
//         children: [
//           ElevatedButton(
//             onPressed: () async {
//               final directory = await getTemporaryDirectory();

//               File newFile = File("${directory.path}${FilesName.csvUsersFile}");

//               await newFile.writeAsString("name, title, job, man");
//               log("File saved ok");
//             },
//             child: Text("Set file"),
//           ),
//           ExportIconButton(),
//           ImportIconButton(),

//           // BlocBuilder<ImportFileCubit, ImportFileState>(
//           //   builder: (context, state) {
//           //     return ListView.builder(
//           //       itemCount: state is! ImportFileSuccess
//           //           ? sl<UserRepoInterface>().getUsers().allUsers().length
//           //           : 10,

//           //     );
//           //   },
//           // ),
//           // ElevatedButton(
//           //   onPressed: () async {
//           //     await ExportFileDataSource.importCSVFile();
//           //   },
//           //   child: Text("import file"),
//           // ),
//         ],
//       ),
//     );
//   }
// }
