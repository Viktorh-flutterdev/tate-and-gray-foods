import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  factory AppNotification.fromMap(String id, Map<String, dynamic> map) {
    final created = map['createdAt'];
    return AppNotification(
      id: id,
      title: map['title'] ?? '',
      body: map['body'] ?? '',
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
      isRead: map['isRead'] ?? false,
    );
  }
}