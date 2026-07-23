import 'package:flutter_dotenv/flutter_dotenv.dart';

class EndPoints {
  EndPoints._();
  ///////////////////////////////////////////////////////
  //& --------- product-controller ----------------------

  static const String user = '';
}

class ApiConstants {
  static const String domain = '192.168.1.6';
  static const String port = '8089';
  static const String baseUrl = 'http://$domain:$port';

  static const String tokenModelKey = 'token_model';
  static const String fcmTokenKey = 'fcm_token';
  static const String tokenTest = '/api/Account/TryTokens';

  static const String _geoapifyBaseUrl = 'https://api.geoapify.com/v1/geocode';
  static const String reverseGeocodingUrl = '$_geoapifyBaseUrl/reverse';
  static String get geoapifyApiKey => dotenv.env['GEOAPIFY_API_KEY'] ?? '';
  static const String mapSearchUrl = '$_geoapifyBaseUrl/autocomplete';

  static const String idempotencyKey = 'IDEMPOTENCY-KEY';
}
