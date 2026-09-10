import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zego_uikit/zego_uikit.dart';

import '../../models/call_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/call_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, required this.user, this.showAppBar = true});

  final UserModel user;
  final bool showAppBar;

  Future<void> _editProfile(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController(text: user.name);
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Name'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null || result.isEmpty) return;

    final updatedUser = user.copyWith(name: result);
    await ref.read(userServiceProvider).updateUser(updatedUser);
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile updated')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUid = ref.watch(authProvider).value?.uid;
    final initials = user.name.trim().isEmpty
        ? '?'
        : user.name.trim().substring(0, 1).toUpperCase();
    final body = SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: user.profileImage == null
                  ? null
                  : NetworkImage(user.profileImage!),
              child: user.profileImage == null
                  ? Text(initials, style: const TextStyle(fontSize: 32))
                  : null,
            ),
            const SizedBox(height: 16),
            Text(
              user.name,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(user.email, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 8),
            Chip(
              avatar: Icon(
                Icons.circle,
                size: 10,
                color: user.isOnline ? Colors.green : Colors.grey,
              ),
              label: Text(user.isOnline ? 'Online' : 'Offline'),
            ),
            const SizedBox(height: 24),
            if (currentUid != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CallButton(
                    currentUserId: currentUid,
                    target: ZegoUIKitUser(id: user.uid, name: user.name),
                    callType: CallType.audio,
                  ),
                  const SizedBox(width: 12),
                  CallButton(
                    currentUserId: currentUid,
                    target: ZegoUIKitUser(id: user.uid, name: user.name),
                    callType: CallType.video,
                  ),
                ],
              ),
            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () => _editProfile(context, ref),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit profile'),
            ),
          ],
        ),
      ),
    );
    return showAppBar
        ? Scaffold(
            appBar: AppBar(title: const Text('Profile')),
            body: body,
          )
        : body;
  }
}
