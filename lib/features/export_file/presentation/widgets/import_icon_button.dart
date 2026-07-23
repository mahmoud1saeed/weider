import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/dependency_injection/di.dart';
import 'package:weider/features/export_file/data/data_sources/file_data_source.dart';
import 'package:weider/features/export_file/data/repos/file_repo_impl.dart';
import 'package:weider/features/export_file/presentation/controllers/import_file/import_file_cubit.dart';

class ImportIconButton extends StatelessWidget {
  const ImportIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ImportFileCubit>(),
      child: BeforeImportIcon(),
    );
  }
}

class BeforeImportIcon extends StatelessWidget {
  const BeforeImportIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () {
        FileRepoImpl(dataSource: sl<FileDataSource>()).importZIP();
      },
      icon: Icon(Icons.import_contacts),
    );
  }
}
