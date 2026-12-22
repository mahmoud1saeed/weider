

class EndPoints {
  EndPoints._();
  ///////////////////////////////////////////////////////
  //& --------- product-controller ----------------------

  static const String user = '';
}

class ApiConstants {
  static const String domain = '192.168.1.6';
  static const String port = '8089';
  static String get cloudinaryBaseUrl => 'https://api.cloudinary.com/v1_1';
  static String cloudinaryUploadEndpoint(String cloudName) => '$cloudinaryBaseUrl/$cloudName/image/upload';
}
