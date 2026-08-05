import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/services/image_picker_service.dart';
import 'package:weider/core/utils/images/app_images.dart';
import 'package:weider/features/user/presentation/controllers/uesr_image/user_image_cubit.dart';
import 'package:weider/features/user/presentation/widgets/add_edit_users_widgets/image_part/image_with_status.dart';

import '../../../../../../core/extension/localization_on_string.dart';
import 'image_choice.dart';

class CustomImageSelection extends StatelessWidget {
  const CustomImageSelection({
    super.key,
    this.imageName,
    required this.isActive,
  });
  final String? imageName;

  ///* active or expired
  final bool isActive;
  Widget _addPhoto(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          SvgPicture.asset(AppVectorImages.uploadCamera),
          Text(
            context.l10n.uploadPhoto,
            style: context.semiB16.withColor(AppColors.primaryLighter),
          ),
        ],
      ),
    );
  }

  Future<void> onTap(BuildContext context) async {
    final cubit = context.read<UserImageCubit>();

    await showModalBottomSheet(
      context: context,
      clipBehavior: Clip.antiAlias,

      builder: (context) {
        return BlocProvider.value(
          value: cubit,
          child: Container(
            padding: EdgeInsets.all(30),
            decoration: BoxDecoration(color: AppColors.surfaceDarkOpacity80),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ImageChoice(
                  icon: Icons.camera_alt_outlined,
                  title: context.l10n.camera,
                  onTap: () async {
                    final imageName = await ImagePickerService.call(
                      source: ImageSource.camera,
                    );

                    await cubit.storeImageName(imageName: imageName);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
                ImageChoice(
                  icon: Icons.filter,
                  title: context.l10n.gallery,
                  onTap: () async {
                    final imageName = await ImagePickerService.call(
                      source: ImageSource.gallery,
                    );
                    await cubit.storeImageName(imageName: imageName);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: () async {
          onTap(context);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            imageName != null && imageName!.isNotEmpty
                ? ImageWithStatus(
                          isActive: isActive,
                          size: (size.width / 3),
                          imageName: imageName,
                        )
                : SizedBox(
                    width: size.width / 3,
                    height: size.width / 3,
                    child: DottedBorder(
                      options: CircularDottedBorderOptions(
                        dashPattern: [10, 6],
                        strokeWidth: 4,
                        color: AppColors.olive,
                      ),
                      child: _addPhoto(context),
                    ),
                  ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    textAlign: TextAlign.center,
                    imageName == null
                        ? context.l10n.imageSelectionHint
                        : context.l10n.updateImage,
                    style: context.med14.copyWith(color: AppColors.lightGray),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
