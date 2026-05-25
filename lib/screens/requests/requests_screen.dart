import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/friend_service.dart';
import '../../widgets/user_card.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final current = context.watch<SessionProvider>().profile!;
    final service = context.read<FriendService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Заявки в друзья')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Входящие',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<UserModel>>(
            stream: service.incomingRequestsStream(current.uid),
            builder: (context, snapshot) {
              final requests = snapshot.data ?? [];
              if (requests.isEmpty) return const _Empty('Новых заявок нет');
              return Column(
                children: requests.map((user) {
                  return UserCard(
                    user: user,
                    trailing: Wrap(
                      spacing: 6,
                      children: [
                        IconButton.filled(
                          icon: const Icon(Icons.check),
                          onPressed: () => service.acceptRequest(
                            currentUid: current.uid,
                            requesterUid: user.uid,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => service.declineRequest(
                            currentUid: current.uid,
                            requesterUid: user.uid,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 24),
          Text(
            'Исходящие',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          StreamBuilder<List<UserModel>>(
            stream: service.outgoingRequestsStream(current.uid),
            builder: (context, snapshot) {
              final requests = snapshot.data ?? [];
              if (requests.isEmpty) {
                return const _Empty('Нет отправленных заявок');
              }
              return Column(
                children: requests.map((user) {
                  return UserCard(
                    user: user,
                    trailing: TextButton(
                      onPressed: () => service.cancelRequest(
                        currentUid: current.uid,
                        targetUid: user.uid,
                      ),
                      child: const Text('Отменить'),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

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
