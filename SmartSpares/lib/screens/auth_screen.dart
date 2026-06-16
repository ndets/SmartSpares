import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/inventory_provider.dart';
import '../providers/app_state.dart';
import 'dashboard_screen.dart';
import 'forgot_password_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isLoading = false;
  bool obscurePassword = true;

  final _emailCtl = TextEditingController();
  final _passwordCtl = TextEditingController();
  final _confirmCtl = TextEditingController();
  UserRole _selectedRole = UserRole.customer;

  String? _emailError;
  String? _passwordError;
  String? _confirmError;

  final Color bg = const Color(0xFF121824);
  final Color card = const Color(0xFF1E293B);
  final Color accent = const Color(0xFFF59E0B);

  @override
  void dispose() {
    _emailCtl.dispose();
    _passwordCtl.dispose();
    _confirmCtl.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      isLogin = !isLogin;
      _emailError = null;
      _passwordError = null;
      _confirmError = null;
    });
  }

  bool _validate() {
    final email = _emailCtl.text.trim();
    final pass = _passwordCtl.text;
    final confirm = _confirmCtl.text;
    bool ok = true;

    if (email.length < 6 || !email.contains('@')) {
      _emailError = 'Enter a valid email';
      ok = false;
    } else {
      _emailError = null;
    }

    if (pass.isEmpty || pass.length < 6) {
      _passwordError = 'Password must be at least 6 chars';
      ok = false;
    } else {
      _passwordError = null;
    }

    if (!isLogin) {
      if (confirm != pass) {
        _confirmError = 'Passwords do not match';
        ok = false;
      } else {
        _confirmError = null;
      }
    }

    setState(() {});
    return ok;
  }

  Future<void> _submit() async {
    if (!_validate()) return;
    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 900));

    final prov = Provider.of<InventoryProvider>(context, listen: false);
    prov.toggleRole(_selectedRole);
    final appProv = Provider.of<AppState>(context, listen: false);
    appProv.setRole(_selectedRole == UserRole.mechanic ? AppUserRole.mechanic : AppUserRole.customer);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', _emailCtl.text.trim());
    await prefs.setString('userRole', _selectedRole.toString());

    if (!mounted) return;
    setState(() => isLoading = false);
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const DashboardScreen()));
  }

  Widget _buildAuthCard(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      color: card,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(isLogin ? 'Welcome' : 'Create Account', style: t.headlineMedium?.copyWith(color: Colors.white)),
                ToggleButtons(
                  isSelected: [isLogin, !isLogin],
                  onPressed: (i) {
                    if ((i == 0) != isLogin) _toggleMode();
                  },
                  color: Colors.white70,
                  selectedColor: Colors.black,
                  fillColor: accent,
                  borderRadius: BorderRadius.circular(8),
                  children: const [
                    Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Text('Login')),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6), child: Text('Sign Up')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) {
                final offsetAnim = Tween<Offset>(begin: const Offset(0.0, 0.1), end: Offset.zero).animate(anim);
                return SlideTransition(position: offsetAnim, child: FadeTransition(opacity: anim, child: child));
              },
              child: SizedBox(
                key: ValueKey(isLogin),
                child: Column(
                  children: [
                    TextField(
                      controller: _emailCtl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        errorText: _emailError,
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordCtl,
                      obscureText: obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        errorText: _passwordError,
                        filled: true,
                        fillColor: Colors.white10,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        suffixIcon: IconButton(
                          icon: Icon(obscurePassword ? Icons.visibility : Icons.visibility_off, color: Colors.white70),
                          onPressed: () => setState(() => obscurePassword = !obscurePassword),
                        ),
                      ),
                    ),
                    if (!isLogin) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _confirmCtl,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          errorText: _confirmError,
                          filled: true,
                          fillColor: Colors.white10,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    if (isLogin)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          style: ButtonStyle(
                            foregroundColor: MaterialStateProperty.resolveWith((states) => accent.withOpacity(states.contains(MaterialState.pressed) ? 0.8 : 1.0)),
                            overlayColor: MaterialStateProperty.all(accent.withOpacity(0.12)),
                          ),
                          onPressed: isLoading
                              ? null
                              : () {
                                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                                },
                          child: const Text('Forgot Password?'),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              const Text('Role:', style: TextStyle(color: Colors.white70)),
              const SizedBox(width: 12),
              DropdownButton<UserRole>(
                value: _selectedRole,
                dropdownColor: card,
                items: const [
                  DropdownMenuItem(value: UserRole.customer, child: Text('Customer')),
                  DropdownMenuItem(value: UserRole.mechanic, child: Text('Mechanic')),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _selectedRole = v);
                },
              ),
            ]),
            const SizedBox(height: 18),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: accent, foregroundColor: Colors.black),
                onPressed: isLoading ? null : _submit,
                child: isLoading ? const CircularProgressIndicator(color: Colors.black) : Text(isLogin ? 'Login' : 'Create Account'),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: isLoading
                  ? null
                  : () {
                      setState(() {
                        isLogin = !isLogin;
                      });
                    },
              child: Text(isLogin ? 'Don\'t have an account? Sign Up' : 'Already have an account? Login', style: const TextStyle(color: Colors.white70)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: _buildAuthCard(context),
          ),
        ),
      ),
    );
  }
}
