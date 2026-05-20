import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../models/chat_thread.dart';
import '../services/chat_service.dart';
import '../services/user_service.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import 'chat_detail_screen.dart';

class ChatListScreen extends StatelessWidget {
  ChatListScreen({super.key, required this.currentUser});

  final AppUser currentUser;
  final ChatService _chatService = ChatService();
  final UserService _userService = UserService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mesajlar')),
      body: StreamBuilder<List<ChatThread>>(
        stream: _chatService.watchChats(currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final chats = snapshot.data ?? const <ChatThread>[];
          if (chats.isEmpty) {
            return const EmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: 'Mesaj kutun bos',
              message:
                  'Ilan detayindan mesaj gondererek sohbet baslatabilirsin.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: chats.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final chat = chats[index];
              final otherId = _chatService.otherParticipant(
                chat,
                currentUser.uid,
              );
              return _ChatTile(
                chat: chat,
                otherId: otherId,
                currentUser: currentUser,
                userService: _userService,
              );
            },
          );
        },
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  const _ChatTile({
    required this.chat,
    required this.otherId,
    required this.currentUser,
    required this.userService,
  });

  final ChatThread chat;
  final String otherId;
  final AppUser currentUser;
  final UserService userService;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppUser?>(
      future: userService.getUser(otherId),
      builder: (context, snapshot) {
        final user = snapshot.data;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundImage: user?.photoUrl.isNotEmpty == true
                  ? NetworkImage(user!.photoUrl)
                  : null,
              child: user?.photoUrl.isNotEmpty == true
                  ? null
                  : const Icon(Icons.person_outline_rounded),
            ),
            title: Text(
              user?.name ?? 'Kullanici',
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            subtitle: Text(
              chat.lastMessage.isEmpty ? 'Sohbet baslatildi' : chat.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(
              chat.lastMessageAt == null
                  ? ''
                  : formatDateTime(chat.lastMessageAt!),
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: AppTheme.mutedText),
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatDetailScreen(
                    chatId: chat.chatId,
                    currentUser: currentUser,
                    otherUserId: otherId,
                    title: user?.name ?? 'Kullanici',
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
