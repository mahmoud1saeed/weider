// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class LoginRequestDto {

  final String email;
  final String password;

  LoginRequestDto({required this.email, required this.password});


  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'email': email,
      'password': password,
    };
  }

  factory LoginRequestDto.fromMap(Map<String, dynamic> map) {
    return LoginRequestDto(
      email: map['email'] as String,
      password: map['password'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory LoginRequestDto.fromJson(String source) => LoginRequestDto.fromMap(json.decode(source) as Map<String, dynamic>);
}



