// lib/models/message.dart
import 'user.dart';
import 'property.dart';
class Message {
  final int id;
  final int senderId;
  final int receiverId;
  final int propertyId;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final User sender;
  final User receiver;
  final Property property;

  Message({
    required this.id,
    required this.senderId,
    required this.receiverId,
    required this.propertyId,
    required this.content,
    required this.isRead,
    required this.createdAt,
    required this.sender,
    required this.receiver,
    required this.property,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      senderId: json['sender_id'],
      receiverId: json['receiver_id'],
      propertyId: json['property_id'],
      content: json['content'],
      isRead: json['is_read'],
      createdAt: DateTime.parse(json['created_at']),
      sender: User.fromJson(json['sender']),
      receiver: User.fromJson(json['receiver']),
      property: Property.fromJson(json['property']),
    );
  }
}