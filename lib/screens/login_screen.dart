import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/demo_data.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/background_scaffold.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _login();
    }
  }

  bool _loading = false;

  Future<void> _login() async {
    setState(() => _loading = true);
    try {
      await AuthService.instance
          .loginUser(email: _email.text.trim(), password: _password.text);
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, AppRoutes.main);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height;
    final logoHeight = height < 760 ? 160.0 : 210.0;

    return BackgroundScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Image.asset(DemoData.logo, height: logoHeight),
              const SizedBox(height: 10),
              const Text('Welcome Back!',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text(
                'Login to continue shopping\nyour favorite style.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppTheme.muted, fontSize: 16, height: 1.35),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: _email,
                hint: 'Email Address',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v != null && v.contains('@') ? null : 'Enter a valid email',
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: _password,
                hint: 'Password',
                icon: Icons.lock_outline,
                obscure: true,
                validator: (v) =>
                    v != null && v.length >= 6 ? null : 'Minimum 6 characters',
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Forgot Password?',
                      style: TextStyle(color: AppTheme.primary)),
                ),
              ),
              const SizedBox(height: 6),
              AppButton(
                  text: _loading ? 'Logging in...' : 'Login',
                  onPressed: _loading ? null : _submit),
              const SizedBox(height: 24),
              const _DividerText(text: 'or continue with'),
              const SizedBox(height: 18),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _Social(icon: Icons.facebook),
                  SizedBox(width: 18),
                  _Social(icon: Icons.apple),
                  SizedBox(width: 18),
                  _Social(icon: Icons.mail_outline),
                ],
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Don’t have an account? '),
                  GestureDetector(
                    onTap: () =>
                        Navigator.pushNamed(context, AppRoutes.register),
                    child: const Text(
                      'Create Account',
                      style: TextStyle(
                          color: AppTheme.primary, fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DividerText extends StatelessWidget {
  final String text;
  const _DividerText({required this.text});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          const Expanded(child: Divider()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(text, style: const TextStyle(color: AppTheme.muted)),
          ),
          const Expanded(child: Divider()),
        ],
      );
}

class _Social extends StatelessWidget {
  final IconData icon;
  const _Social({required this.icon});

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: 26,
        backgroundColor: Colors.white,
        child: Icon(icon,
            size: 28,
            color: icon == Icons.facebook ? Colors.blue : Colors.black),
      );
}
