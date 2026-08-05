import 'dart:developer';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:weider/core/managers/shared_pref_manager.dart';

class UserImageCubit extends Cubit<String?> {
  UserImageCubit() : super(null);

  Future<void> storeImageName({required String? imageName}) async {
    if (imageName != null && imageName.isNotEmpty) {
      final isStored = await SharedPrefManager.storedImageName(
        imageName: imageName,
      );
      isStored ? emit(imageName) : null;
      log("You stored image in path $imageName");
    }
  }

  Future<void> getImageName() async {
    log("image Name = ${await SharedPrefManager.getImageName()}");
    emit(await SharedPrefManager.getImageName());
  }
}
