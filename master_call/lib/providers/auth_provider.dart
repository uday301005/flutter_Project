import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

class AuthNotifier extends Notifier<AsyncValue<User?>> {
  @override
  AsyncValue<User?> build() {
    return AsyncData(ref.read(authServiceProvider).currentUser);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();

    try {
      final authService = ref.read(authServiceProvider);
      final userService = ref.read(userServiceProvider);

      final credential = await authService.register(
        email: email,
        password: password,
      );

      final firebaseUser = credential.user;

      if (firebaseUser == null) {
        throw Exception('User creation failed');
      }
      final trimmedName = name.trim();
      final user = UserModel(
        uid: firebaseUser.uid,
        name: trimmedName.isNotEmpty ? trimmedName : email.split('@').first,
        email: email,
        isOnline: true,
      );

      await userService.createUser(user);
      await authService.sendEmailVerification();

      state = AsyncData(firebaseUser);
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint('REGISTER FIREBASE ERROR');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');

      state = AsyncError(e.message ?? 'Registration failed', stackTrace);
    } catch (e, stackTrace) {
      debugPrint('REGISTER ERROR: $e');

      state = AsyncError(e, stackTrace);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = const AsyncLoading();

    try {
      final authService = ref.read(authServiceProvider);

      final credential = await authService.login(
        email: email,
        password: password,
      );

      final user = credential.user;
      if (user == null) {
        throw Exception('Login failed');
      }
      state = AsyncData(await authService.reloadCurrentUser());
    } on FirebaseAuthException catch (e, stackTrace) {
      debugPrint('LOGIN FIREBASE ERROR');
      debugPrint('Code: ${e.code}');
      debugPrint('Message: ${e.message}');

      state = AsyncError(e.message ?? 'Login failed', stackTrace);
    } catch (e, stackTrace) {
      debugPrint('LOGIN ERROR: $e');

      state = AsyncError(e, stackTrace);
    }
  }

  Future<User?> reloadCurrentUser() async {
    final user = await ref.read(authServiceProvider).reloadCurrentUser();
    state = AsyncData(user);
    return user;
  }

  Future<void> resendEmailVerification() async {
    await ref.read(authServiceProvider).sendEmailVerification();
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    debugPrint('PASSWORD RESET PROVIDER: started');
    try {
      await ref.read(authServiceProvider).sendPasswordResetEmail(email: email);
      debugPrint('PASSWORD RESET PROVIDER: service returned success');
    } on FirebaseAuthException catch (error, stackTrace) {
      debugPrint('PASSWORD RESET PROVIDER: FirebaseAuthException');
      debugPrint('Code: ${error.code}');
      debugPrint('Message: ${error.message}');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  Future<void> logout() async {
    final authService = ref.read(authServiceProvider);

    await authService.logout();

    state = const AsyncData(null);

    debugPrint('LOGOUT SUCCESS');
  }
}

final authProvider = NotifierProvider<AuthNotifier, AsyncValue<User?>>(
  AuthNotifier.new,
);
