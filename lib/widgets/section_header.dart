import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onViewAll;
  const SectionHeader({super.key, required this.title, this.onViewAll});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: const TextStyle(fontFamily: 'serif', fontSize: 21, fontWeight: FontWeight.w900))),
        if (onViewAll != null)
          TextButton.icon(
            onPressed: onViewAll,
            label: const Text('See All', style: TextStyle(color: AppTheme.primary, fontWeight: FontWeight.w700)),
            icon: const SizedBox.shrink(),
          ),
      ],
    );
  }
}
