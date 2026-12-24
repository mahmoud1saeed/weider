import 'package:flutter/material.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/utils/images/app_png_images.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/show_image_preview.dart';

import '../../../../../../core/managers/image_manager.dart';

class ImageReview extends StatelessWidget {
  const ImageReview({
    super.key,
    required this.userModel,
    this.size,
    this.borderRadius,
  });

  final UserModel userModel;
  final double? size;
  final double? borderRadius;

  @override
  Widget build(BuildContext context) {
    final resolvedSize = size ?? 24.sp(context);
    final resolvedRadius = borderRadius ?? 16.0;
    final image = userModel.imageName == null
        ? Image.asset(AppPngImages.unkownPerson, fit: BoxFit.cover)
        : Image.file(
            ImageManager.getImageFile(userModel.imageName!),
            cacheHeight: 600,
            cacheWidth: 600,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Image.asset(AppPngImages.unkownPerson, fit: BoxFit.cover);
            },
          );

    return ClipRRect(
      clipBehavior: Clip.hardEdge,
      borderRadius: BorderRadius.circular(resolvedRadius),
      child: SizedBox(
        width: resolvedSize,
        height: resolvedSize,
        child: InkWell(
          onTap: userModel.imageName != null && userModel.imageName!.isNotEmpty
              ? () => showImagePreview(context, imageName: userModel.imageName!)
              : null,
          child: image,
        ),
      ),
    );
  }
}
