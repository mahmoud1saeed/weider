import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';

class ImportIconButton extends StatelessWidget {
  const ImportIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BeforeImportIcon();
  }
}

class BeforeImportIcon extends StatelessWidget {
  const BeforeImportIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        await context.read<ImportFileCubit>().importZipFile();
      },
      icon: Icon(Icons.download_outlined),
    );
  }
}
