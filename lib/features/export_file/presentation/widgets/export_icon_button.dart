import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/export_file/presentation/controllers/export_file/export_file_cubit.dart';

class ExportIconButton extends StatelessWidget {
  const ExportIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BeforeExportIconButton();
  }
}

class BeforeExportIconButton extends StatelessWidget {
  const BeforeExportIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        await context.read<ExportFileCubit>().exportZipFile();
      },
      icon: Icon(Icons.share),
    );
  }
}
