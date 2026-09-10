import 'package:flutter/material.dart';
import 'package:zego_uikit/zego_uikit.dart';

import '../models/call_model.dart';
import '../models/user_model.dart';
import 'call_button.dart';

class UserTile extends StatelessWidget {
  const UserTile({
    super.key,
    required this.user,
    required this.currentUserId,
    required this.onProfile,
  });

  final UserModel user;
  final String currentUserId;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final zegoUser = ZegoUIKitUser(id: user.uid, name: user.name);
    final initials = user.name.trim().isEmpty
        ? '?'
        : user.name.trim().substring(0, 1).toUpperCase();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Stack(
                clipBehavior: Clip.none,
                children: [
                  CircleAvatar(
                    backgroundImage: user.profileImage == null
                        ? null
                        : NetworkImage(user.profileImage!),
                    child: user.profileImage == null ? Text(initials) : null,
                  ),
                  Positioned(
                    right: -1,
                    bottom: -1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: user.isOnline ? Colors.green : Colors.grey,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const SizedBox(width: 11, height: 11),
                    ),
                  ),
                ],
              ),
              title: Text(
                user.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(
                user.email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: onProfile,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.circle,
                      size: 8,
                      color: user.isOnline ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 5),
                    Text(user.isOnline ? 'Online' : 'Offline'),
                  ],
                ),
                CallButton(
                  currentUserId: currentUserId,
                  target: zegoUser,
                  callType: CallType.audio,
                ),
                CallButton(
                  currentUserId: currentUserId,
                  target: zegoUser,
                  callType: CallType.video,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
