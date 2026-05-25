import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/chat_model.dart';
import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/chat_service.dart';
import '../../services/friend_service.dart';
import '../../widgets/avatar.dart';
import 'chat_screen.dart';

class ChatsScreen extends StatelessWidget {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SessionProvider>().profile!;
    return Scaffold(
      appBar: AppBar(title: const Text('Чаты')),
      body: StreamBuilder<List<ChatModel>>(
        stream: context.read<ChatService>().chatsStream(current.uid),
        builder: (context, snapshot) {
          final chats = snapshot.data ?? [];
          if (chats.isEmpty) {
            return const Center(child: Text('Начните чат с другом'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: chats.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final chat = chats[index];
              final friendUid = chat.participants.firstWhere(
                (uid) => uid != current.uid,
                orElse: () => current.uid,
              );
              return _ChatTile(
                currentUid: current.uid,
                friendUid: friendUid,
                chat: chat,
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
    required this.currentUid,
    required this.friendUid,
    required this.chat,
  });

  final String currentUid;
  final String friendUid;
  final ChatModel chat;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<UserModel>>(
      stream: context.read<FriendService>().friendsStream(currentUid),
      builder: (context, snapshot) {
        UserModel? friend;
        for (final user in snapshot.data ?? <UserModel>[]) {
          if (user.uid == friendUid) {
            friend = user;
            break;
          }
        }
        final friendUser = friend;
        if (friendUser == null) return const SizedBox.shrink();
        final unread = chat.unreadCount[currentUid] ?? 0;
        return Card(
          child: ListTile(
            leading: UserAvatar(user: friendUser),
            title: Text(friendUser.username),
            subtitle: Text(
              chat.lastMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  chat.lastMessageAt == null
                      ? ''
                      : DateFormat('HH:mm').format(chat.lastMessageAt!),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (unread > 0)
                  Badge(
                    label: Text('$unread'),
                    child: const SizedBox(width: 20, height: 20),
                  ),
              ],
            ),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(friend: friendUser, chatId: chat.id),
              ),
            ),
          ),
        );
      },
    );
  }
}
