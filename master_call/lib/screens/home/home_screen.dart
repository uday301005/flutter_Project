import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../core/config/zego_config.dart';
import '../../providers/user_provider.dart';
import '../../providers/call_provider.dart';
import '../../widgets/bottom_nav.dart';
import '../contacts/contacts_screen.dart';
import '../history/call_history_screen.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(currentUserProfileProvider);
    final profile = profileState.value;
    final pages = [
      const ContactsScreen(),
      const CallHistoryScreen(),
      if (profile != null)
        ProfileScreen(user: profile, showAppBar: false)
      else
        Center(
          child: profileState.isLoading
              ? const CircularProgressIndicator()
              : const Text('Profile unavailable'),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(['Contacts', 'History', 'Profile'][_selectedIndex]),
        actions: [
          IconButton(
            onPressed: () async {
              await ref.read(zegoCallServiceProvider).dispose();
              await ref.read(authProvider.notifier).logout();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          if (!ZegoConfig.isConfigured)
            const MaterialBanner(
              content: Text(
                'Paste your ZEGOCLOUD AppSign in lib/core/config/zego_config.dart to enable calling.',
              ),
              actions: [SizedBox.shrink()],
            ),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _selectedIndex,
        onChanged: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
