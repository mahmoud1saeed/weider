import 'package:weider/core/exceptions.dart';

sealed class AppResult {}

class Success extends AppResult {}

class Cancelled extends AppResult {}

class Failed extends AppResult {
  final AppException exception;

  Failed({required this.exception});
}
