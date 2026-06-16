import 'dart:ui';

import 'package:flutter/material.dart';
import 'forgot_password_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  bool _obscure = true;
  bool _isLoading = false;

  final Color _bgStart = const Color(0xFF121824);
  final Color _bgEnd = const Color(0xFF0A0F1D);
  final Color _accent = const Color(0xFFF59E0B);

  @override
  void dispose() {
    _emailCtl.dispose();
    _passwordCtl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailCtl.text.trim();
    final pass = _passwordCtl.text;
    if (email.isEmpty || !email.contains('@') || pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter valid credentials')));
      return;
    }
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _isLoading = false);
    // On success you would navigate or notify parent
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          // Base car image layer (network)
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
          // Contrast overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [_bgStart.withOpacity(0.85), _bgEnd.withOpacity(0.95)],
                ),
              ),
            ),
          ),
          // Foreground glass card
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
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.04),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0x33F59E0B)),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Welcome Back', style: t.headlineSmall?.copyWith(color: Colors.white)),
                          const SizedBox(height: 8),
                          Text('Sign in to continue', style: t.bodyMedium?.copyWith(color: Colors.white70)),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _emailCtl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.email, color: _accent),
                              labelText: 'Email',
                              filled: true,
                              fillColor: Colors.white10,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordCtl,
                            obscureText: _obscure,
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.lock, color: _accent),
                              labelText: 'Password',
                              filled: true,
                              fillColor: Colors.white10,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                              suffixIcon: IconButton(
                                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off, color: Colors.white70),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            style: const TextStyle(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              style: ButtonStyle(
                                foregroundColor: MaterialStateProperty.resolveWith((states) => _accent.withOpacity(states.contains(MaterialState.pressed) ? 0.8 : 1.0)),
                                overlayColor: MaterialStateProperty.all(_accent.withOpacity(0.12)),
                              ),
                              onPressed: _isLoading ? null : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen())),
                              child: const Text('Forgot Password?'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 48,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(backgroundColor: _accent, foregroundColor: Colors.black),
                              onPressed: _isLoading ? null : _login,
                              child: _isLoading ? const CircularProgressIndicator(color: Colors.black) : const Text('Login'),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text('Don\'t have an account?', style: TextStyle(color: Colors.white70)),
                              TextButton(
                                onPressed: () {},
                                child: const Text('Sign Up', style: TextStyle(color: Colors.white)),
                              )
                            ],
                          )
                        ],
                      ),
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
}
