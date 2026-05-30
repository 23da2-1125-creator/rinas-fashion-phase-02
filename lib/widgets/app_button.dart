import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool outlined;
  const AppButton(
      {super.key,
      required this.text,
      this.onPressed,
      this.icon,
      this.outlined = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 20),
        label: Text(text,
            style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: outlined ? AppTheme.primary : Colors.white)),
        style: ElevatedButton.styleFrom(
          elevation: outlined ? 0 : 8,
          shadowColor: AppTheme.primary.withValues(alpha: .25),
          backgroundColor: outlined ? Colors.white : AppTheme.primary,
          foregroundColor: outlined ? AppTheme.primary : Colors.white,
          side: outlined
              ? const BorderSide(color: AppTheme.primary)
              : BorderSide.none,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
    );
  }
}
