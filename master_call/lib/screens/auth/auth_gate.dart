import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../../providers/call_provider.dart';
import '../home/home_screen.dart';
import '../splash/splash_screen.dart';
import 'login_screen.dart';
import 'verify_email_screen.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authProvider);
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SplashScreen(message: 'Checking your session...');
        }
        final authState = ref.read(authProvider);
        final user = authState.hasValue ? authState.value : snapshot.data;
        if (user == null) return const LoginScreen();
        if (!user.emailVerified) return const VerifyEmailScreen();
        return const _SessionBootstrap();
      },
    );
  }
}

class _SessionBootstrap extends ConsumerStatefulWidget {
  const _SessionBootstrap();

  @override
  ConsumerState<_SessionBootstrap> createState() => _SessionBootstrapState();
}

class _SessionBootstrapState extends ConsumerState<_SessionBootstrap> {
  late final Future<void> _sessionFuture = _initialize();

  Future<void> _initialize() async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;
    final profile = await ref
        .read(userServiceProvider)
        .getUser(firebaseUser.uid);
    final name = profile?.name.trim().isNotEmpty == true
        ? profile!.name
        : (firebaseUser.email?.split('@').first ?? firebaseUser.uid);
    final zego = ref.read(zegoCallServiceProvider);
    zego.setNavigatorKey(navigatorKey);
    await zego.initialize(uid: firebaseUser.uid, displayName: name);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _sessionFuture,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Could not start calling: ${snapshot.error}'),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const SplashScreen();
        }
        return const HomeScreen();
      },
    );
  }
}

final navigatorKey = GlobalKey<NavigatorState>();
