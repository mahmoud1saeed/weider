import 'package:weider/core/apis_helper/errors/app_error_model.dart';

sealed class AppResult {}

class Success extends AppResult {}

class Cancelled extends AppResult {}

class Failed extends AppResult {
  final AppErrorModel exception;

  Failed({required this.exception});
}
