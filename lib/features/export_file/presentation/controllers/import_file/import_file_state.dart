part of 'import_file_cubit.dart';


sealed class ImportFileState {}

final class ImportFileInitial extends ImportFileState {}
final class ImportFileLoading extends ImportFileState {}
final class ImportFileSuccess extends ImportFileState {}
final class ImportFileFailed extends ImportFileState {}
