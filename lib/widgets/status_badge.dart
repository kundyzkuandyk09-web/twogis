import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/user_model.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.user, super.key});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    final color = user.isOnline
        ? const Color(0xFF1BA84A)
        : Theme.of(context).colorScheme.outline;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          user.isOnline ? 'online' : _lastSeen(user.lastSeen),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  String _lastSeen(DateTime? value) {
    if (value == null) return 'был(а) недавно';
    final difference = DateTime.now().difference(value);
    if (difference.inMinutes < 10) return 'был(а) недавно';
    if (difference.inHours < 24) return 'был(а) ${difference.inHours} ч назад';
    return 'был(а) ${DateFormat('dd.MM HH:mm').format(value)}';
  }
}
