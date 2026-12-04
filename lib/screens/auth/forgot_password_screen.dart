import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;

  Future<void> _send() async {
    if (_email.text.trim().isEmpty) return;
    setState(() => _loading = true);
    try {
      await _auth.sendPasswordReset(_email.text);
    } on FirebaseAuthException catch (e) {
      // Do not reveal whether the email is registered (as in Figma A05).
      if (e.code == 'invalid-email' || e.code == 'network-request-failed') {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(AuthService.message(e))));
        }
        setState(() => _loading = false);
        return;
      }
    }
    if (!mounted) return;
    setState(() => _loading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "We'll send you a password reset link if the email exists.",
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Forgot password')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Enter your email and we will send you a reset link.',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loading ? null : _send,
              child: const Text('Send Reset Link'),
            ),
          ],
        ),
      ),
    );
  }
}
