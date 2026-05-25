import 'package:flutter/material.dart';

import '../models/user_model.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.user, this.radius = 24, super.key});

  final UserModel user;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return CircleAvatar(
      radius: radius,
      backgroundColor: color,
      backgroundImage: user.avatarUrl.isEmpty
          ? null
          : NetworkImage(user.avatarUrl),
      child: user.avatarUrl.isEmpty
          ? Text(
              user.username.isEmpty ? '?' : user.username[0].toUpperCase(),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onPrimary,
                fontWeight: FontWeight.w800,
              ),
            )
          : null,
    );
  }
}
