import 'dart:convert';

class AppUserCredential {
  final String accessToken;
  final String idToken;

  AppUserCredential({required this.accessToken, required this.idToken});

  factory AppUserCredential.credential({
    required String accessToken,
    required String idToken,
  }) {
    return AppUserCredential(accessToken: accessToken, idToken: idToken);
  }
  AppUserCredential copyWith({String? accessToken, String? idToken}) {
    return AppUserCredential(
      accessToken: accessToken ?? this.accessToken,
      idToken: idToken ?? this.idToken,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'accessToken': accessToken, 'idToken': idToken};
  }

  factory AppUserCredential.fromMap(Map<String, dynamic> map) {
    return AppUserCredential(
      accessToken: map['accessToken'] as String,
      idToken: map['idToken'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory AppUserCredential.fromJson(String source) =>
      AppUserCredential.fromMap(json.decode(source) as Map<String, dynamic>);
}
