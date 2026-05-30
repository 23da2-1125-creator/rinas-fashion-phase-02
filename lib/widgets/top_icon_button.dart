import 'package:flutter/material.dart';

class TopIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const TopIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: .08),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: SizedBox(height: 42, width: 42, child: Icon(icon, size: 22)),
      ),
    );
  }
}
