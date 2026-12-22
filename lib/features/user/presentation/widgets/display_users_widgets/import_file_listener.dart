import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/utils/custom_snack_bar.dart';
import 'package:weider/features/sharing_file/presentation/controllers/import_file/import_file_cubit.dart';
import 'package:weider/features/sharing_file/presentation/widgets/dialogs/import_progress_dialog.dart';
import 'package:weider/features/user/presentation/controllers/user_cubit/user_cubit.dart';

class ImportFileListener extends StatefulWidget {
  const ImportFileListener({super.key, required this.child});

  final Widget child;

  @override
  State<ImportFileListener> createState() => _ImportFileListenerState();
}

class _ImportFileListenerState extends State<ImportFileListener> {
  bool _isImportDialogOpen = false;

  void _onImportStateChanged(BuildContext context, ImportFileState state) {
    if (state is ImportFileLoading && !_isImportDialogOpen) {
      _isImportDialogOpen = true;
      showDialog(
        context: context,
        barrierDismissible: false,
        useRootNavigator: true,
        builder: (_) => BlocProvider.value(
          value: context.read<ImportFileCubit>(),
          child: const ImportProgressDialog(),
        ),
      );
      return;
    }

    if (state is ImportFileCancelled) {
      showCustomSnackBar(
        context,
        context.l10n.importedCancel,
        status: SnackBarStatus.info,
      );
      return;
    }

    if (state is ImportFileSuccess || state is ImportFileFailed) {
      if (state is ImportFileSuccess) {
        context.read<UserCubit>().getAllUsers();
        showCustomSnackBar(
          context,
          context.l10n.importedSuccessfully,
          status: SnackBarStatus.success,
        );
      } else {
        showCustomSnackBar(
          context,
          context.l10n.importedFailed,
          status: SnackBarStatus.failure,
        );
      }
      if (_isImportDialogOpen) {
        _isImportDialogOpen = false;
        Navigator.of(context, rootNavigator: true).pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ImportFileCubit, ImportFileState>(
      listener: _onImportStateChanged,
      child: widget.child,
    );
  }
}
