import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/constants/language_enum.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/utils/locale_cubit.dart';

class SwitchLanguageButton extends StatelessWidget {
  const SwitchLanguageButton({super.key});

  @override
  Widget build(BuildContext context) {
    final locale = context.watch<LocaleCubit>().state;

    return SegmentedButton<AppLanguage>(
      style: ButtonStyle(
        padding: WidgetStateProperty.all(const EdgeInsets.all(0)),
        visualDensity: VisualDensity.compact,
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadiusGeometry.circular(8),
          ),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return Colors.transparent;
        }),
      ),
      multiSelectionEnabled: false,
      selected: {
        locale.languageCode == AppLanguage.ar.name
            ? AppLanguage.ar
            : AppLanguage.en,
      },
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: AppLanguage.en,
          label: Text(
            'EN',
            style: context.med12.withColor(
              locale.languageCode == AppLanguage.ar.name
                  ? AppColors.white
                  : AppColors.surface,
            ),
          ),
        ),
        ButtonSegment(
          value: AppLanguage.ar,
          label: Text(
            'AR',
            style: context.med12.withColor(
              locale.languageCode == AppLanguage.ar.name
                  ? AppColors.surface
                  : AppColors.white,
            ),
          ),
        ),
      ],
      onSelectionChanged: (value) {
        context.read<LocaleCubit>().changeLanguage(value.first);
      },
    );
  }
}
