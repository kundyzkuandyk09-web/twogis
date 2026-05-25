import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/chat_service.dart';
import '../../services/friend_service.dart';
import '../../widgets/user_card.dart';
import '../chat/chat_screen.dart';
import '../profile/user_profile_screen.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SessionProvider>().profile!;
    final friends = context.read<FriendService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Друзья'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              controller: _search,
              hintText: 'Поиск пользователей',
              leading: const Icon(Icons.search),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Section(
            title: 'Мои друзья',
            child: StreamBuilder<List<UserModel>>(
              stream: friends.friendsStream(current.uid),
              builder: (context, snapshot) {
                final data = snapshot.data ?? [];
                if (data.isEmpty) {
                  return const _Empty(text: 'Добавьте друзей из списка ниже');
                }
                return Column(
                  children: data.map((user) {
                    return UserCard(
                      user: user,
                      onTap: () => _openProfile(user),
                      trailing: IconButton.filledTonal(
                        icon: const Icon(Icons.chat_bubble_outline),
                        onPressed: () => _openChat(current, user),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          _Section(
            title: 'Все пользователи',
            child: StreamBuilder<List<UserModel>>(
              stream: friends.usersStream(
                currentUid: current.uid,
                query: _query,
              ),
              builder: (context, snapshot) {
                final data = snapshot.data ?? [];
                if (data.isEmpty) {
                  return const _Empty(text: 'Пользователи не найдены');
                }
                return Column(
                  children: data.map((user) {
                    return UserCard(
                      user: user,
                      onTap: () => _openProfile(user),
                      trailing: _FriendAction(current: current, user: user),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openChat(UserModel current, UserModel user) {
    final chatId = context.read<ChatService>().chatIdFor(current.uid, user.uid);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatScreen(friend: user, chatId: chatId),
      ),
    );
  }

  void _openProfile(UserModel user) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => UserProfileScreen(user: user)));
  }
}

class _FriendAction extends StatelessWidget {
  const _FriendAction({required this.current, required this.user});

  final UserModel current;
  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final service = context.read<FriendService>();
    if (current.friends.contains(user.uid)) {
      return IconButton(
        tooltip: 'Удалить',
        onPressed: () =>
            service.removeFriend(currentUid: current.uid, friendUid: user.uid),
        icon: const Icon(Icons.person_remove_outlined),
      );
    }
    if (current.outgoingRequests.contains(user.uid)) {
      return IconButton(
        tooltip: 'Отменить заявку',
        onPressed: () =>
            service.cancelRequest(currentUid: current.uid, targetUid: user.uid),
        icon: const Icon(Icons.schedule),
      );
    }
    if (current.incomingRequests.contains(user.uid)) {
      return FilledButton(
        onPressed: () => service.acceptRequest(
          currentUid: current.uid,
          requesterUid: user.uid,
        ),
        child: const Text('Принять'),
      );
    }
    return FilledButton.icon(
      onPressed: () =>
          service.sendRequest(fromUid: current.uid, toUid: user.uid),
      icon: const Icon(Icons.person_add_alt),
      label: const Text('Добавить'),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(child: Text(text)),
      ),
    );
  }
}
