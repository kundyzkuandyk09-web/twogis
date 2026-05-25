import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/session_provider.dart';
import '../../services/auth_service.dart';
import '../../services/storage_service.dart';
import '../../widgets/avatar.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editing = false;
  late final TextEditingController _username;
  late final TextEditingController _bio;

  @override
  void initState() {
    super.initState();
    final profile = context.read<SessionProvider>().profile!;
    _username = TextEditingController(text: profile.username);
    _bio = TextEditingController(text: profile.bio);
  }

  @override
  void dispose() {
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<SessionProvider>().profile!;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль'),
        actions: [
          IconButton(
            onPressed: () => setState(() => _editing = !_editing),
            icon: Icon(_editing ? Icons.close : Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Stack(
              children: [
                UserAvatar(user: profile, radius: 54),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: IconButton.filled(
                    onPressed: () => _pickAvatar(profile.uid),
                    icon: const Icon(Icons.camera_alt_outlined),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _editing
                ? _EditProfile(
                    username: _username,
                    bio: _bio,
                    onSave: () => _save(profile),
                  )
                : _ProfileInfo(user: profile),
          ),
          const SizedBox(height: 18),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Друзья'),
                  trailing: Text('${profile.friendsCount}'),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.location_on_outlined),
                  title: const Text('Делиться геолокацией'),
                  subtitle: const Text('Видно только друзьям'),
                  value: profile.locationSharingEnabled,
                  onChanged: (value) {
                    // Location toggling is also available on the map screen.
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Откройте карту для управления геолокацией',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => context.read<AuthService>().signOut(),
            icon: const Icon(Icons.logout),
            label: const Text('Выйти'),
          ),
        ],
      ),
    );
  }

  Future<void> _save(UserModel profile) async {
    await context.read<AuthService>().updateProfile(
      profile.copyWith(username: _username.text.trim(), bio: _bio.text.trim()),
    );
    if (mounted) setState(() => _editing = false);
  }

  Future<void> _pickAvatar(String uid) async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 82,
    );
    if (image == null || !mounted) return;
    final url = await context.read<StorageService>().uploadAvatar(
      uid: uid,
      file: image,
    );
    if (!mounted) return;
    await context.read<AuthService>().updateAvatar(url);
  }
}

class _ProfileInfo extends StatelessWidget {
  const _ProfileInfo({required this.user});

  final UserModel user;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('info'),
      children: [
        Text(
          user.username,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(user.email),
        const SizedBox(height: 8),
        Text(
          user.bio.isEmpty ? 'Bio пока пустой' : user.bio,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _EditProfile extends StatelessWidget {
  const _EditProfile({
    required this.username,
    required this.bio,
    required this.onSave,
  });

  final TextEditingController username;
  final TextEditingController bio;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('edit'),
      children: [
        TextField(
          controller: username,
          decoration: const InputDecoration(labelText: 'Username'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: bio,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(labelText: 'Bio'),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onSave,
          icon: const Icon(Icons.save),
          label: const Text('Сохранить'),
        ),
      ],
    );
  }
}
