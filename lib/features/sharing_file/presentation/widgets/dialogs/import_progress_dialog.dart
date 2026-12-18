import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/extension/locale_on_context.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';

import '../../controllers/import_file/import_file_cubit.dart';

class ImportProgressDialog extends StatelessWidget {
  const ImportProgressDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(16),
        side: BorderSide(color: AppColors.primaryLighter, width: .25),
      ),
      title: Text(
        "جاري الاستيراد ...",
        locale: context.locale,
        textAlign: TextAlign.center,
        style: context.semiB18.withColor(AppColors.lightGray),
      ),
      content: BlocBuilder<ImportFileCubit, ImportFileState>(
        builder: (context, state) {
          if (state is! ImportFileLoading) {
            return const SizedBox();
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.progress.message,
                style: context.med14.withColor(AppColors.primaryLighter),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: state.progress.isIndeterminate
                    ? null
                    : state.progress.value,

                color: AppColors.primary,
              ),
              const SizedBox(height: 8),
              Text(
                '${state.progress.current}/${state.progress.total}',
                style: context.med14.withColor(AppColors.primary),
              ),
            ],
          );
        },
      ),
    );
  }
}
