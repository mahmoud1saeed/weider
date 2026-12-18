// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class CloudinaryUploadResponse {
  final String? publicId;
  final String? secureUrl;

  CloudinaryUploadResponse({this.publicId, this.secureUrl});



  factory CloudinaryUploadResponse.fromMap(Map<String, dynamic> map) {
    return CloudinaryUploadResponse(
      publicId: map['public_id'] as String,
      secureUrl: map['secure_url'] as String,
    );
  }


  factory CloudinaryUploadResponse.fromJson(String source) => CloudinaryUploadResponse.fromMap(json.decode(source) as Map<String, dynamic>);
}
