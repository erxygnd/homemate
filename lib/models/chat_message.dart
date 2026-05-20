import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/formatters.dart';

class ChatMessage {
  const ChatMessage({
    required this.messageId,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.text,
    required this.createdAt,
    required this.isRead,
  });

  final String messageId;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String text;
  final DateTime createdAt;
  final bool isRead;

  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      'chatId': chatId,
      'senderId': senderId,
      'receiverId': receiverId,
      'text': text,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }

  factory ChatMessage.fromMap(String id, Map<String, dynamic> data) {
    return ChatMessage(
      messageId: data['messageId'] as String? ?? id,
      chatId: data['chatId'] as String? ?? '',
      senderId: data['senderId'] as String? ?? '',
      receiverId: data['receiverId'] as String? ?? '',
      text: data['text'] as String? ?? '',
      createdAt: dateFromJson(data['createdAt']) ?? DateTime.now(),
      isRead: data['isRead'] as bool? ?? false,
    );
  }
}
