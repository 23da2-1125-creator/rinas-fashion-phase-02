import 'package:flutter/material.dart';

import '../core/app_routes.dart';
import '../core/app_theme.dart';
import '../data/demo_data.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/background_scaffold.dart';
import '../widgets/top_icon_button.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept terms and privacy policy')),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      setState(() {});
      _register();
    }
  }

  bool _loading = false;

  Future<void> _register() async {
    setState(() => _loading = true);
    try {
      await AuthService.instance.registerUser(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _pass.text,
          phone: _phone.text.trim());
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
    final logoHeight = height < 760 ? 130.0 : 160.0;

    return BackgroundScaffold(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TopIconButton(
                    icon: Icons.arrow_back_ios_new,
                    onTap: () => Navigator.pop(context)),
              ),
              const SizedBox(height: 6),
              Image.asset(DemoData.logo, height: logoHeight),
              const Text('Create Your Account',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              const Text(
                'Sign up and start exploring the latest fashion\nfor everyone.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.muted),
              ),
              const SizedBox(height: 20),
              AppTextField(
                  controller: _name,
                  hint: 'Full Name',
                  icon: Icons.person_outline,
                  validator: (v) => v != null && v.trim().length > 2
                      ? null
                      : 'Enter your name'),
              const SizedBox(height: 13),
              AppTextField(
                  controller: _email,
                  hint: 'Email Address',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) => v != null && v.contains('@')
                      ? null
                      : 'Enter a valid email'),
              const SizedBox(height: 13),
              AppTextField(
                  controller: _phone,
                  hint: 'Phone Number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) =>
                      v != null && v.length >= 9 ? null : 'Enter phone number'),
              const SizedBox(height: 13),
              AppTextField(
                  controller: _pass,
                  hint: 'Password',
                  icon: Icons.lock_outline,
                  obscure: true,
                  validator: (v) => v != null && v.length >= 6
                      ? null
                      : 'Minimum 6 characters'),
              const SizedBox(height: 13),
              AppTextField(
                  controller: _confirm,
                  hint: 'Confirm Password',
                  icon: Icons.lock_reset,
                  obscure: true,
                  validator: (v) =>
                      v == _pass.text ? null : 'Password does not match'),
              const SizedBox(height: 12),
              CheckboxListTile(
                value: _agree,
                onChanged: (v) => setState(() => _agree = v ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                activeColor: AppTheme.primary,
                title: const Text(
                    'I agree to the Terms of use and privacy policy',
                    style: TextStyle(fontSize: 13)),
              ),
              const SizedBox(height: 8),
              AppButton(
                  text: _loading ? 'Registering...' : 'Register',
                  onPressed: _loading ? null : _submit),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Already have an account? '),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text('Login',
                        style: TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800)),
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
