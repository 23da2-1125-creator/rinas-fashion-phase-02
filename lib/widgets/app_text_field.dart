import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  const AppTextField({super.key, required this.controller, required this.hint, this.icon, this.obscure = false, this.keyboardType = TextInputType.text, this.validator});

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(prefixIcon: icon == null ? null : Icon(icon), hintText: hint),
    );
  }
}
