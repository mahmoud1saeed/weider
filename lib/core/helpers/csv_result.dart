import '../exceptions.dart';

sealed class CsvResult<T> {}

class CsvSuccess<T> extends CsvResult<T> {
  final T data;

  CsvSuccess(this.data);
}

class CsvFailure<T> extends CsvResult<T> {
  final CsvFieldException error;

  CsvFailure(this.error);
}
