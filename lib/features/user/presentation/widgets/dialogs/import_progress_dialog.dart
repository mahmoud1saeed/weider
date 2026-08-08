import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../sharing_file/presentation/controllers/import_file/import_file_cubit.dart';

class ImportProgressDialog extends StatelessWidget {
  const ImportProgressDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Importing...'),
      content: BlocBuilder<ImportFileCubit, ImportFileState>(
        builder: (context, state) {
          if (state is! ImportFileLoading) {
            return const SizedBox();
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(state.progress.message),
              const SizedBox(height: 16),
              LinearProgressIndicator(value: state.progress.value),
              const SizedBox(height: 8),
              Text('${state.progress.current}/${state.progress.total}'),
            ],
          );
        },
      ),
    );
  }
}
