import 'dart:io';

import 'package:flutter/material.dart';
import 'package:weider/core/extension/device_info_on_num.dart';
import 'package:weider/core/utils/images/app_png_images.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/presentation/widgets/display_users_widgets/UserCard/show_image_preview.dart';

class ImageReview extends StatelessWidget {
  const ImageReview({super.key, required this.userModel});

  final UserModel userModel;

  @override
  Widget build(BuildContext context) {
    final image = userModel.imagePath == null
        ? Image.asset(AppPngImages.unkownPerson, fit: BoxFit.cover)
        : Image.file(
            File(userModel.imagePath!),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Image.asset(AppPngImages.unkownPerson, fit: BoxFit.cover);
            },
          );

    return ClipRRect(
      clipBehavior: Clip.hardEdge,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 24.sp(context),
        height: 24.sp(context),
        child: InkWell(
          onTap: userModel.imagePath != null
              ? () => showImagePreview(context, imagePath: userModel.imagePath!)
              : null,
          child: image,
        ),
      ),
    );
  }
}
