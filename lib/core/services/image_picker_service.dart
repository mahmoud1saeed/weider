import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

import '../managers/image_manager.dart';

class ImagePickerService {
  ImagePickerService._();

  static final ImagePicker _picker = ImagePicker();

  ///1. Get image file extension
  ///2. Create unique image name
  ///3. save it in new `images` directory path
  ///4. return `imageName.extension` not `imagePath`
  static Future<String?> call({required ImageSource source}) async {
    final picked = await _picker.pickImage(source: source);

    if (picked == null) return null;
    final extension = p.extension(picked.path);
    final imageName = ImageManager.createImageName(extension);
    await ImageManager.save(image: picked, imageName: imageName);

    return imageName;
  }
}
