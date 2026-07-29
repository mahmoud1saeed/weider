import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/helpers/import_result.dart';
import 'package:weider/features/export_file/domain/use_cases/import_file_use_case.dart';

import '../../../../../core/dtos/import_progress.dart';

part 'import_file_state.dart';

class ImportFileCubit extends Cubit<ImportFileState> {
  final ImportFileUseCase _usecase;

  ImportFileCubit({required ImportFileUseCase usecase})
    : _usecase = usecase,
      super(ImportFileInitial());

  Future<void> importZipFile({String? sharedFilePath}) async {
      final res = await _usecase.importZipFile(
        sharedFilePath: sharedFilePath,
        onprogress: (progress) {
          emit(ImportFileLoading(progress: progress));
        },
      );
    
   

    switch (res) {
      case Failed _:
        {
          emit(
            ImportFileFailed(
              error: "Failed to import zip File, please try again",
            ),
          );
        }

      case Success _:
        {
          emit(ImportFileSuccess());
        }

      case Cancelled _:
        {
          emit(ImportFileCancelled());
        }
    }
  }
}
