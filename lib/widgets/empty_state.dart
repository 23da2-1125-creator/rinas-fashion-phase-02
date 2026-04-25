import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import 'app_button.dart';

class EmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.title, required this.subtitle, required this.icon, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 46, backgroundColor: AppTheme.primaryLight, child: Icon(icon, color: AppTheme.primary, size: 42)),
            const SizedBox(height: 18),
            Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: AppTheme.muted)),
            if (onAction != null) ...[
              const SizedBox(height: 22),
              AppButton(text: 'Start Shopping', onPressed: onAction),
            ]
          ],
        ),
      ),
    );
  }
}
