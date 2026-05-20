import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/chat_message.dart';
import '../models/chat_thread.dart';

class ChatService {
  ChatService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _chats =>
      _firestore.collection('chats');

  CollectionReference<Map<String, dynamic>> get _messages =>
      _firestore.collection('messages');

  Stream<List<ChatThread>> watchChats(String uid) {
    return _chats
        .where('participants', arrayContains: uid)
        .orderBy('lastMessageAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatThread.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<ChatMessage>> watchMessages(String chatId) {
    return _messages
        .where('chatId', isEqualTo: chatId)
        .orderBy('createdAt')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ChatMessage.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<ChatThread> startChat({
    required String currentUserId,
    required String otherUserId,
    String? listingId,
  }) async {
    final participants = [currentUserId, otherUserId]..sort();
    final chatId = participants.join('_');
    final ref = _chats.doc(chatId);
    final snapshot = await ref.get();
    if (!snapshot.exists) {
      final thread = ChatThread(
        chatId: chatId,
        participants: participants,
        lastMessage: '',
        lastMessageAt: null,
        listingId: listingId,
      );
      await ref.set(thread.toMap());
      return thread;
    }
    if (listingId != null) {
      await ref.set({'listingId': listingId}, SetOptions(merge: true));
    }
    return ChatThread.fromMap(chatId, snapshot.data()!);
  }

  Future<void> sendMessage({
    required String chatId,
    required String senderId,
    required String receiverId,
    required String text,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final messageRef = _messages.doc();
    final now = DateTime.now();
    final message = ChatMessage(
      messageId: messageRef.id,
      chatId: chatId,
      senderId: senderId,
      receiverId: receiverId,
      text: trimmed,
      createdAt: now,
      isRead: false,
    );
    final batch = _firestore.batch();
    batch.set(messageRef, message.toMap());
    batch.set(_chats.doc(chatId), {
      'chatId': chatId,
      'lastMessage': trimmed,
      'lastMessageAt': Timestamp.fromDate(now),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  String otherParticipant(ChatThread thread, String uid) {
    return thread.participants.firstWhere(
      (participant) => participant != uid,
      orElse: () => uid,
    );
  }
}
