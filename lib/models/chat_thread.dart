import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/formatters.dart';

class ChatThread {
  const ChatThread({
    required this.chatId,
    required this.participants,
    required this.lastMessage,
    required this.lastMessageAt,
    this.listingId,
  });

  final String chatId;
  final List<String> participants;
  final String lastMessage;
  final DateTime? lastMessageAt;
  final String? listingId;

  Map<String, dynamic> toMap() {
    return {
      'chatId': chatId,
      'participants': participants,
      'lastMessage': lastMessage,
      'lastMessageAt': lastMessageAt == null
          ? null
          : Timestamp.fromDate(lastMessageAt!),
      'listingId': listingId,
    };
  }

  factory ChatThread.fromMap(String id, Map<String, dynamic> data) {
    return ChatThread(
      chatId: data['chatId'] as String? ?? id,
      participants: List<String>.from(
        data['participants'] as List? ?? const [],
      ),
      lastMessage: data['lastMessage'] as String? ?? '',
      lastMessageAt: dateFromJson(data['lastMessageAt']),
      listingId: data['listingId'] as String?,
    );
  }
}
