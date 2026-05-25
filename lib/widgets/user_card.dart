import 'package:flutter/material.dart';

import '../models/user_model.dart';
import 'avatar.dart';
import 'status_badge.dart';

class UserCard extends StatelessWidget {
  const UserCard({
    required this.user,
    required this.trailing,
    this.onTap,
    super.key,
  });

  final UserModel user;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        leading: UserAvatar(user: user),
        title: Text(
          user.username,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(user.bio.isEmpty ? user.email : user.bio),
            const SizedBox(height: 2),
            StatusBadge(user: user),
          ],
        ),
        trailing: trailing,
      ),
    );
  }
}
