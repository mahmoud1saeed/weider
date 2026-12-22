part of 'import_file_cubit.dart';

sealed class ImportFileState {}

final class ImportFileInitial extends ImportFileState {}

final class ImportFileCancelled extends ImportFileState {}

final class ImportFileLoading extends ImportFileState {
  final ImportProgress progress;

  ImportFileLoading({required this.progress});
}

final class ImportFileSuccess extends ImportFileState {
  ImportFileSuccess();
}

final class ImportFileFailed extends ImportFileState {
  final String error;

  ImportFileFailed({required this.error});
}
