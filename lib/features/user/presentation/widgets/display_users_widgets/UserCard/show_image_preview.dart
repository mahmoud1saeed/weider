import 'dart:io';

import 'package:flutter/material.dart';

void showImagePreview(BuildContext context, {required String imagePath}) {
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
            child: Image.file(File(imagePath), fit: BoxFit.contain),
          ),
        ),
      );
    },
  );
}
