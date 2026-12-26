import 'package:flutter/material.dart';
import '../core/theme/feathered_colors.dart';
import '../services/user_api_service.dart';
import '../state/app_controller.dart';

enum _AuthMode { login, signup, forgot, reset }

class AuthScreen extends StatefulWidget {
  final AppController controller;

  const AuthScreen({super.key, required this.controller});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  _AuthMode _mode = _AuthMode.login;
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  String? _notice;

  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _username = TextEditingController();
  final _location = TextEditingController();
  final _nationality = TextEditingController();
  final _birthDate = TextEditingController();
  final _resetToken = TextEditingController();
  String _gender = 'Male';

  Future<void> _submit() async {
    setState(() {
      _loading = true;
      _error = null;
      _notice = null;
    });
    final api = UserApiService.instance;

    try {
      if (_mode == _AuthMode.login) {
        final res = await api.login(email: _email.text, password: _password.text);
        if (res.success && res.user != null) {
          await widget.controller.completeLogin(res.user!, res.token);
        } else {
          setState(() => _error = res.error ?? 'Invalid email or password.');
        }
      } else if (_mode == _AuthMode.signup) {
        final res = await api.signup(
          username: _username.text,
          email: _email.text,
          password: _password.text,
          location: _location.text,
          nationality: _nationality.text,
          birthDate: _birthDate.text,
          gender: _gender,
        );
        if (res.success && res.user != null) {
          await widget.controller.completeLogin(res.user!, res.token);
        } else {
          setState(() => _error = res.error ?? 'Registration failed.');
        }
      } else if (_mode == _AuthMode.forgot) {
        final res = await api.forgotPassword(_email.text);
        if (res.success) {
          setState(() {
            _notice = 'Reset instructions sent. Enter your reset token below.';
            _mode = _AuthMode.reset;
          });
        } else {
          setState(() => _error = res.error ?? 'Could not send reset email.');
        }
      } else {
        final res = await api.resetPassword(
          token: _resetToken.text,
          password: _password.text,
          confirmPassword: _confirmPassword.text,
        );
        if (res.success) {
          setState(() {
            _notice = 'Password updated! Please log in.';
            _mode = _AuthMode.login;
          });
        } else {
          setState(() => _error = res.error ?? 'Password reset failed.');
        }
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    _username.dispose();
    _location.dispose();
    _nationality.dispose();
    _birthDate.dispose();
    _resetToken.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final title = switch (_mode) {
      _AuthMode.login => 'Welcome back',
      _AuthMode.signup => 'Create account',
      _AuthMode.forgot => 'Forgot password',
      _AuthMode.reset => 'Reset password',
    };

    return Scaffold(
      backgroundColor: c.bgScreen,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.asset(
                        'assets/images/app_icon.png',
                        width: 72,
                        height: 72,
                        errorBuilder: (_, __, ___) => Container(
                          width: 72,
                          height: 72,
                          color: c.primaryBlue,
                          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 36),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'feathered',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, color: c.primaryBlue, letterSpacing: -0.6),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: c.textPrimary),
                  ),
                  const SizedBox(height: 22),
                  if (_error != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: c.dangerBg, borderRadius: BorderRadius.circular(12)),
                      child: Text(_error!, style: TextStyle(color: c.dangerText, fontSize: 13)),
                    ),
                  if (_notice != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: c.bgBlueTint, borderRadius: BorderRadius.circular(12)),
                      child: Text(_notice!, style: TextStyle(color: c.primaryBlue, fontSize: 13)),
                    ),
                  if (_mode == _AuthMode.signup) ...[
                    TextField(controller: _username, decoration: const InputDecoration(labelText: 'Username', prefixIcon: Icon(Icons.alternate_email))),
                    const SizedBox(height: 12),
                  ],
                  if (_mode != _AuthMode.reset) ...[
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_mode == _AuthMode.reset) ...[
                    TextField(controller: _resetToken, decoration: const InputDecoration(labelText: 'Reset Token', prefixIcon: Icon(Icons.vpn_key_outlined))),
                    const SizedBox(height: 12),
                  ],
                  if (_mode != _AuthMode.forgot) ...[
                    TextField(
                      controller: _password,
                      obscureText: _obscure,
                      decoration: InputDecoration(
                        labelText: _mode == _AuthMode.reset ? 'New Password (min 8)' : 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_mode == _AuthMode.reset) ...[
                    TextField(
                      controller: _confirmPassword,
                      obscureText: _obscure,
                      decoration: const InputDecoration(labelText: 'Confirm Password', prefixIcon: Icon(Icons.lock_outline)),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_mode == _AuthMode.signup) ...[
                    TextField(controller: _location, decoration: const InputDecoration(labelText: 'City / Location', prefixIcon: Icon(Icons.location_on_outlined))),
                    const SizedBox(height: 12),
                    TextField(controller: _nationality, decoration: const InputDecoration(labelText: 'Country / Nationality', prefixIcon: Icon(Icons.flag_outlined))),
                    const SizedBox(height: 12),
                    TextField(controller: _birthDate, decoration: const InputDecoration(labelText: 'Birth Date (YYYY-MM-DD)', prefixIcon: Icon(Icons.cake_outlined))),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _gender,
                      decoration: const InputDecoration(labelText: 'Gender'),
                      items: const [
                        DropdownMenuItem(value: 'Male', child: Text('Male')),
                        DropdownMenuItem(value: 'Female', child: Text('Female')),
                        DropdownMenuItem(value: 'Other', child: Text('Other')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _gender = v);
                      },
                    ),
                    const SizedBox(height: 16),
                  ],
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: c.primaryBlue,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      child: _loading
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4))
                          : Text(
                              switch (_mode) {
                                _AuthMode.login => 'Log In',
                                _AuthMode.signup => 'Sign Up',
                                _AuthMode.forgot => 'Send Reset Link',
                                _AuthMode.reset => 'Update Password',
                              },
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (_mode == _AuthMode.login) ...[
                    TextButton(
                      onPressed: () => setState(() => _mode = _AuthMode.forgot),
                      child: const Text('Forgot password?'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _mode = _AuthMode.signup),
                      child: const Text("Don't have an account? Sign up"),
                    ),
                  ] else
                    TextButton(
                      onPressed: () => setState(() => _mode = _AuthMode.login),
                      child: const Text('Back to Log In'),
                    ),
                  const SizedBox(height: 6),
                  TextButton(
                    onPressed: () => widget.controller.navigateBack(),
                    child: Text('Continue browsing as Guest', style: TextStyle(color: c.textSecondary)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
