import 'package:flutter/material.dart';
import 'package:weider/core/managers/image_manager.dart';

void showImagePreview(BuildContext context, {required String imageName}) {
  showDialog(
    context: context,
    barrierColor: Colors.black87,
    builder: (_) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(
              ImageManager.getImageFile(imageName),
              fit: BoxFit.contain,
              cacheHeight: 600,
              cacheWidth: 600,
            ),
          ),
        ),
      );
    },
  );
}
