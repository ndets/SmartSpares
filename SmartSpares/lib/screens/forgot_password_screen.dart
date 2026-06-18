import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtl = TextEditingController();
  bool _isLoading = false;
  bool _sent = false;

  Color bgStart = const Color(0xFF121824);
  Color bgEnd = const Color(0xFF0A0F1D);
  Color accent = const Color(0xFFF59E0B);

  @override
  void dispose() {
    _emailCtl.dispose();
    super.dispose();
  }

  Future<void> _ensureFirebaseInitialized() async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }

    await Firebase.initializeApp();
  }

  Future<void> _sendResetLink() async {
    final email = _emailCtl.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Invalid Email'),
          content: const Text('Please enter a valid email address.'),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await _ensureFirebaseInitialized();
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Success'),
          content: const Text('Success! A secure password reset link has been dispatched to your inbox.'),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
        ),
      );
      if (!mounted) return;
      Navigator.of(context).pop();
    } on FirebaseAuthException catch (e) {
      String message = 'An error occurred. Please try again.';
      if (e.code == 'user-not-found') {
        message = 'No account found for that email address.';
      } else if (e.code == 'invalid-email') {
        message = 'The email address is invalid.';
      } else if (e.message != null && e.message!.isNotEmpty) {
        message = e.message!;
      }
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Unable to Send Reset Link'),
          content: Text(message),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Error'),
          content: const Text('An unexpected error occurred. Please try again later.'),
          actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK'))],
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          // Background image (network) with placeholder and graceful error fallback
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1617814076367-b759c7d7e738?q=80&w=1200',
              fit: BoxFit.cover,
              loadingBuilder: (context, child, progress) {
                if (progress == null) return child;
                return Container(color: const Color(0xFF0A0F1D));
              },
              errorBuilder: (_, __, ___) => Container(color: const Color(0xFF0A0F1D)),
            ),
          ),
          // Gradient overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [bgStart.withOpacity(0.85), bgEnd.withOpacity(0.95)],
                ),
              ),
            ),
          ),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0x33F59E0B)),
                      ),
                      padding: const EdgeInsets.all(20),
                      child: _sent ? _buildConfirmation(t) : _buildForm(t),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(TextTheme t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Forgot Password', style: t.headlineSmall?.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        Text('Enter your registered email address and we will send a reset link.', style: t.bodyMedium?.copyWith(color: Colors.white70)),
        const SizedBox(height: 18),
        TextField(
          controller: _emailCtl,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.email, color: accent),
            labelText: 'Registered Email Address',
            filled: true,
            fillColor: Colors.white10,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
          ),
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 48,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
            onPressed: _isLoading ? null : _sendResetLink,
            child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text('Send Reset Link'),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Back to Login', style: TextStyle(color: Colors.white70)),
        ),
      ],
    );
  }

  Widget _buildConfirmation(TextTheme t) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(Icons.check_circle_outline, size: 72, color: accent),
        const SizedBox(height: 12),
        Text('Check Your Email', style: t.headlineSmall?.copyWith(color: Colors.white)),
        const SizedBox(height: 8),
        Text('We sent a password reset link to your email. Follow the instructions to reset your password.', style: t.bodyMedium?.copyWith(color: Colors.white70), textAlign: TextAlign.center),
        const SizedBox(height: 18),
        SizedBox(
          height: 44,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: BorderSide(color: accent)),
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Back to Login'),
          ),
        ),
      ],
    );
  }
}
