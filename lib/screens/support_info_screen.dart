import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class SupportInfoScreen extends StatelessWidget {
  final String title;

  const SupportInfoScreen({super.key, required this.title});

  String get _body {
    switch (title) {
      case 'Help Center':
        return 'Browse order, delivery, return, and account help here. Full help articles can be connected later.';
      case 'Contact Us':
        return 'Need help? Contact Rinas Fashion support by phone, WhatsApp, or email. Live contact integrations can be added later.';
      case 'Privacy Policy':
        return 'We respect your privacy. Customer profile, order, and address data are used only to provide store services.';
      case 'Terms & Conditions':
        return 'Orders, returns, payments, and account use are subject to Rinas Fashion store policies.';
      default:
        return 'Information will be available soon.';
    }
  }

  IconData get _icon {
    switch (title) {
      case 'Help Center':
        return Icons.help_outline;
      case 'Contact Us':
        return Icons.chat_bubble_outline;
      case 'Privacy Policy':
        return Icons.privacy_tip_outlined;
      case 'Terms & Conditions':
        return Icons.description_outlined;
      default:
        return Icons.info_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: AppTheme.primaryLight,
                  child: Icon(_icon, color: AppTheme.primary, size: 34),
                ),
                const SizedBox(height: 16),
                Text(title,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Text(
                  _body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.muted,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
