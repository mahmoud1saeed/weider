import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:weider/core/apis_helper/api_constants.dart';
import 'package:weider/core/apis_helper/dio_generic.dart';
import 'package:weider/core/constants/env_keys.dart';
import 'package:weider/core/dtos/cloudinary_upload_response.dart';
import 'package:weider/core/exceptions.dart';
import 'package:weider/core/managers/image_manager.dart';

class CloudinaryService {
  final DioGeneric _dio;

  CloudinaryService({required DioGeneric dio}) : _dio = dio;

  Future<CloudinaryUploadResponse> uploadImage(String imageName) async {
    final cloudName = dotenv.env[EnvKeys.cloudinaryName];
    final uploadPreset = dotenv.env[EnvKeys.cloudinaryUploadPreset];

    if (cloudName == null || uploadPreset == null) {
      throw CloudinaryException('Cloudinary configuration is missing', 400);
    }

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        ImageManager.getImagePath(imageName),
        filename: ImageManager.getImageName(
          ImageManager.getImagePath(imageName),
        ),
      ),
      'upload_preset': uploadPreset,
    });

    try {
      final response = await _dio.post(
        ApiConstants.cloudinaryUploadEndpoint(cloudName),
        data: formData,
      );

      return CloudinaryUploadResponse.fromMap(response.data);
    } on DioException catch (e) {
      throw (
        CloudinaryException(
          "Failed to upload image: ${e.message}",
          e.response?.statusCode,
        ),
      );
    }
  }
}
