import 'dart:convert';

class NotificationPayload {
  final String? id;
  final String? type;
  final String? title;
  final String? body;
  final Map<String, dynamic> data;

  const NotificationPayload({
    this.id,
    this.type,
    this.title,
    this.body,
    this.data = const {},
  });

  factory NotificationPayload.fromMap(Map<String, dynamic> map) {
    return NotificationPayload(
      id: map['id']?.toString(),
      type: map['type']?.toString(),
      title: map['title']?.toString(),
      body: map['body']?.toString(),
      data: Map<String, dynamic>.from(map),
    );
  }

  factory NotificationPayload.fromJson(String source) {
    try {
      final json = jsonDecode(source);

      return NotificationPayload.fromMap(Map<String, dynamic>.from(json));
    } catch (e) {
      return const NotificationPayload();
    }
  }

  String toJson() {
    return jsonEncode(data);
  }
}
