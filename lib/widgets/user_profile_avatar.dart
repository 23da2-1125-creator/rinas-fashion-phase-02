import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/profile_service.dart';

class UserProfileAvatar extends StatelessWidget {
  final double radius;
  final Widget? overlay;

  const UserProfileAvatar({
    super.key,
    this.radius = 44,
    this.overlay,
  });

  static const _placeholderImage = 'assets/images/profile_placeholder.png';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      debugPrint('profileImageUrl loaded: no logged-in user');
      return _AvatarFrame(radius: radius, child: _placeholder());
    }

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data();
        final profileImageUrl =
            (data?['profileImageUrl'] as String?)?.trim() ?? '';
        debugPrint('profileImageUrl loaded: $profileImageUrl');
        final isValidUrl = isValidProfileImageUrl(profileImageUrl);

        final image = isValidUrl
            ? CachedNetworkImage(
                imageUrl: profileImageUrl,
                cacheKey: profileImageUrl,
                fit: BoxFit.cover,
                width: radius * 2,
                height: radius * 2,
                placeholder: (_, __) => const ColoredBox(
                  color: AppTheme.primaryLight,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (_, __, ___) => _placeholder(),
              )
            : _placeholder();

        return _AvatarFrame(
          radius: radius,
          overlay: overlay,
          child: image,
        );
      },
    );
  }

  Widget _placeholder() {
    return Image.asset(
      _placeholderImage,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => const ColoredBox(
        color: AppTheme.primaryLight,
        child: Icon(Icons.person, color: AppTheme.primary, size: 34),
      ),
    );
  }
}

class _AvatarFrame extends StatelessWidget {
  final double radius;
  final Widget child;
  final Widget? overlay;

  const _AvatarFrame({
    required this.radius,
    required this.child,
    this.overlay,
  });

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: ColoredBox(
                color: AppTheme.primaryLight,
                child: child,
              ),
            ),
          ),
          if (overlay != null) overlay!,
        ],
      ),
    );
  }
}
