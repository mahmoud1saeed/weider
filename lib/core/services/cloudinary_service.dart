import 'package:cloudinary_url_gen/cloudinary.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class CloudinaryService {

  void init (){

    var cloud = Cloudinary.fromStringUrl(
      'cloudinary://${dotenv.env['CLOUDINARY_KEY']}:${dotenv.env['CLOUDINARY_SECRET_KEY']}@${dotenv.env['CLOUDINARY_NAME']}',
    );
    cloud.config.urlConfig.secure = true;

  }
  
}