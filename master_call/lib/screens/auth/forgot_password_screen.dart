import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _busy = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = _emailController.text.trim();
    debugPrint('PASSWORD RESET UI: send pressed');
    debugPrint('PASSWORD RESET UI: email length=${email.length}');
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      debugPrint('PASSWORD RESET UI: validation failed');
      _show('Please enter a valid email address.');
      return;
    }
    debugPrint('PASSWORD RESET UI: validation passed');
    setState(() => _busy = true);
    try {
      debugPrint('PASSWORD RESET UI: calling auth provider');
      await ref
          .read(authProvider.notifier)
          .sendPasswordResetEmail(email: email);
      debugPrint('PASSWORD RESET UI: auth provider returned success');
      if (mounted) {
        setState(() => _sent = true);
        debugPrint('PASSWORD RESET UI: success state shown');
      }
    } on FirebaseAuthException catch (error) {
      debugPrint('PASSWORD RESET FIREBASE ERROR');
      debugPrint('Code: ${error.code}');
      debugPrint('Message: ${error.message}');
      if (mounted) _show(_firebaseMessage(error));
    } catch (error, stackTrace) {
      debugPrint('PASSWORD RESET UI: UNEXPECTED ERROR: $error');
      debugPrint('$stackTrace');
      _show('Could not send the reset email. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _show(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _firebaseMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'That email address is invalid.';
      case 'too-many-requests':
        return 'Too many requests. Please wait and try again later.';
      case 'network-request-failed':
        return 'Network error. Check your connection and try again.';
      default:
        return error.message ?? 'Could not send the reset email.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: _sent
            ? _SuccessView(
                onBack: () => Navigator.of(context).pop(),
                onTryAgain: () => setState(() => _sent = false),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Reset your password',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Enter your account email and we will send you a reset link.',
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: _busy ? null : _send,
                    child: _busy
                        ? const CircularProgressIndicator()
                        : const Text('Send reset email'),
                  ),
                  TextButton(
                    onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    child: const Text('Back to login'),
                  ),
                ],
              ),
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.onBack, required this.onTryAgain});
  final VoidCallback onBack;
  final VoidCallback onTryAgain;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.mark_email_read_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          const Text(
            'Password reset email sent. Check your inbox and spam folder.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(onPressed: onBack, child: const Text('Back to login')),
          TextButton(
            onPressed: onTryAgain,
            child: const Text('Try another email'),
          ),
        ],
      ),
    );
  }
}
