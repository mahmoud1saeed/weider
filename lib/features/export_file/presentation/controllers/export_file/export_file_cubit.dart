import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/export_file/domain/use_cases/export_file_use_case.dart';

import '../../../../../core/helpers/import_result.dart';

part 'export_file_state.dart';

class ExportFileCubit extends Cubit<ExportFileState> {
  final ExportFileUseCase _exportFileUseCase;

  ExportFileCubit({required ExportFileUseCase exportFileUseCase})
    : _exportFileUseCase = exportFileUseCase,
      super(ExportFileInitial());

  Future<void> exportZipFile() async {
    emit(ExportFileLoading());

    final res = await _exportFileUseCase.exportZipFile();
    switch (res) {
      case Failed _:
        {
          emit(
            ExportFileFailed(
              error: "Failed to export zip File, please try again",
            ),
          );
        }

      case Success _:
        {
          emit(ExportFileSuccess());
        }

      case Cancelled _:
        {
          emit(ExportFileCancelled());
        }
    }
    
  }
}
