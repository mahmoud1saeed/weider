import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../managers/image_manager.dart';

class ImagePickerService {
  ImagePickerService._();

  static final ImagePicker _picker = ImagePicker();

  static const double maxImageWidth = 800;
  static const double maxImageHeight = 800;
  static const int imageQuality = 75;
/// TODO 
  /// Picks an image resized to max 800x800 at 75% quality, saves it to the
  /// app's images directory with a UUID filename, and returns `imageName`.
  static Future<String?> call({required ImageSource source}) async {
    final picked = await _picker.pickImage(
      source: source,
      // maxWidth: maxImageWidth,
      // maxHeight: maxImageHeight,
      // imageQuality: imageQuality,
    );

    if (picked == null) return null;
    final rawExt = p.extension(picked.path);
    final extension = rawExt.isEmpty ? '.jpg' : rawExt;
    final imageName = ImageManager.createImageName(extension);
    await ImageManager.save(image: picked, imageName: imageName);

    return imageName;
  }
}
