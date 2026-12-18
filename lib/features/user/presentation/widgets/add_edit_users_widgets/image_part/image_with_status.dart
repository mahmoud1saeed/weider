import 'package:flutter/material.dart';
import 'package:weider/core/extension/localization_on_string.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/core/theme/app_colors.dart';
import 'package:weider/core/utils/images/app_png_images.dart';

import '../../display_users_widgets/UserCard/show_image_preview.dart';

class ImageWithStatus extends StatelessWidget {
  const ImageWithStatus({
    super.key,
    this.imageName,
    required this.isActive,
    required this.size,
  });
  final String? imageName;
  final bool isActive;

  /// width value and height value
  final double size;

  Widget imageFile(String? imageName, double width) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(
          width: 2,
          color: isActive ? AppColors.primary : AppColors.errorDark,
          // strokeAlign: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: isActive ? AppColors.primary : AppColors.errorDark,
            blurRadius: 1.5,
            spreadRadius: .2,
            blurStyle: BlurStyle.outer,
          ),
        ],
        borderRadius: BorderRadius.circular(12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(12),
        child: imageName != null && imageName.isNotEmpty
            ? Image.file(
                ImageManager.getImageFile(imageName),
                cacheWidth: 400,
                cacheHeight: 400,
                fit: BoxFit.cover,
                width: width,
                height: width,
                errorBuilder: (_, _, _) => Image.asset(
                  AppPngImages.unkownPerson,
                  fit: BoxFit.cover,
                  width: width,
                  height: width,
                ),
              )
            : Image.asset(
                AppPngImages.unkownPerson,
                fit: BoxFit.cover,
                width: width,
                height: width,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: AlignmentGeometry.center,
      children: [
        InkWell(
          onTap: imageName != null && imageName!.isNotEmpty
              ? () => showImagePreview(context, imageName: imageName!)
              : null,

          child: imageFile(imageName, size),
        ),

        PositionedDirectional(
          top: 0,
          end: 0,
          child: Container(
            decoration: BoxDecoration(
              color: isActive ? AppColors.primary : AppColors.errorDark,
              borderRadius: const BorderRadiusDirectional.only(
                bottomStart: Radius.circular(24),
              ),
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 4, 10),
            child: Text(
              isActive ? context.l10n.active : context.l10n.expired,
              style: context.med14.copyWith(letterSpacing: 1),
            ),
          ),
        ),
      ],
    );
  }
}
