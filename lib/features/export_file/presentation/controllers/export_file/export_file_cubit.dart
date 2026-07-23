import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/export_file/domain/use_cases/export_file_use_case.dart';

part 'export_file_state.dart';

class ExportFileCubit extends Cubit<ExportFileState> {
  final ExportFileUseCase _exportFileUseCase;

  ExportFileCubit({required ExportFileUseCase exportFileUseCase})
    : _exportFileUseCase = exportFileUseCase,
      super(ExportFileInitial());

  Future<void> exportCSV() async {
    emit(ExportFileLoading());

    try {
      await _exportFileUseCase.exportCSV();
      emit(ExportFileSuccess());
    } catch (e) {
      emit(ExportFileFailed());
    }
  }
}
