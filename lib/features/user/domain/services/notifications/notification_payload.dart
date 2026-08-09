import 'dart:convert';

class NotificationPayload {
  final String userId;
  final String type;

  NotificationPayload({required this.userId, required this.type});

  String encode() {
    return jsonEncode({"userId": userId, "type": type});
  }

  factory NotificationPayload.decode(String source) {
    final map = jsonDecode(source);

    return NotificationPayload(userId: map["userId"], type: map["type"]);
  }
}
