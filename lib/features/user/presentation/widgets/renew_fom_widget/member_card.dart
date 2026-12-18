import 'package:flutter/material.dart';
import 'package:weider/core/extension/text_style_on_context.dart';
import 'package:weider/core/extension/with_color_on_text_style.dart';
import 'package:weider/core/managers/image_manager.dart';
import 'package:weider/core/utils/images/app_png_images.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

import '../../../../../core/theme/app_colors.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.user});
  final UserModel user;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceOpacity80,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.white, width: .1),
      ),
      child: Row(
        children: [
          Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 2),
                ),
                child: CircleAvatar(
                  radius: 34,
                  child: ClipRRect(
                    borderRadius: BorderRadiusGeometry.circular(34),
                    child: user.imageName != null && user.imageName!.isNotEmpty
                        ? Image.file(
                            ImageManager.getImageFile(user.imageName!),
                            cacheWidth: 256,
                            cacheHeight: 256,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Image.asset(
                              AppPngImages.unkownPerson,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Image.asset(
                            AppPngImages.unkownPerson,
                            fit: BoxFit.cover,
                          ),
                  ),
                ),
              ),

              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: Container(
                  height: 24,
                  width: 24,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primary,
                  ),
                  child: const Icon(
                    Icons.verified,
                    size: 14,
                    color: Colors.black,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.name,
                  style: context.semiB20.withColor(AppColors.white),
                ),
                if (user.phone != null && user.phone!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    user.phone!,
                    style: context.med14.withColor(AppColors.gray),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
