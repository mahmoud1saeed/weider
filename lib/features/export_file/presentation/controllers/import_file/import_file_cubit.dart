import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/features/export_file/domain/use_cases/import_file_use_case.dart';

part 'import_file_state.dart';

class ImportFileCubit extends Cubit<ImportFileState> {
  final ImportFileUseCase _usecase;

  ImportFileCubit({required ImportFileUseCase usecase})
    : _usecase = usecase,
      super(ImportFileInitial());

  importCSV() async {
    emit(ImportFileLoading());
    try {
      await _usecase.importCSV();
      emit(ImportFileSuccess());
    } catch (e) {
      emit(ImportFileFailed());
    }
  }
}
