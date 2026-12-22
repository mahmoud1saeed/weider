part of 'export_file_cubit.dart';

sealed class ExportFileState {}

final class ExportFileInitial extends ExportFileState {}

final class ExportFileLoading extends ExportFileState {}

final class ExportFileSuccess extends ExportFileState {}

final class ExportFileCancelled extends ExportFileState {}

final class ExportFileFailed extends ExportFileState {
  final String error;

  ExportFileFailed({required this.error});
}
