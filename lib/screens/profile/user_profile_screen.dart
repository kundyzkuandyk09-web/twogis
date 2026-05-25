import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/chat_service.dart';
import '../../services/friend_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/status_badge.dart';
import '../chat/chat_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({required this.user, super.key});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SessionProvider>().profile!;
    return Scaffold(
      appBar: AppBar(title: Text(user.username)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: UserAvatar(user: user, radius: 58)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              user.username,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(height: 6),
          Center(child: StatusBadge(user: user)),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(user.bio.isEmpty ? user.email : user.bio),
            ),
          ),
          const SizedBox(height: 12),
          if (current.friends.contains(user.uid))
            FilledButton.icon(
              onPressed: () {
                final chatId = context.read<ChatService>().chatIdFor(
                  current.uid,
                  user.uid,
                );
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(friend: user, chatId: chatId),
                  ),
                );
              },
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Открыть чат'),
            )
          else
            FilledButton.icon(
              onPressed: () => context.read<FriendService>().sendRequest(
                fromUid: current.uid,
                toUid: user.uid,
              ),
              icon: const Icon(Icons.person_add_alt),
              label: const Text('Добавить в друзья'),
            ),
        ],
      ),
    );
  }
}
