import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class ProfileImageView extends StatelessWidget {
  final String? imagePath;
  final Uint8List? imageBytes;
  final double size;
  final bool showEditBadge;

  const ProfileImageView({
    super.key,
    required this.imagePath,
    this.imageBytes,
    this.size = 96,
    this.showEditBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: AppTheme.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: _ProfileImage(
                  path: imagePath,
                  bytes: imageBytes,
                  iconSize: size * .48,
                ),
              ),
            ),
          ),
          if (showEditBadge)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child:
                    const Icon(Icons.camera_alt, color: Colors.white, size: 15),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileImage extends StatelessWidget {
  static const _placeholderImage = 'assets/images/profile_placeholder.png';

  final String? path;
  final Uint8List? bytes;
  final double iconSize;

  const _ProfileImage({
    required this.path,
    required this.bytes,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final safePath = path?.trim();

    if (kIsWeb && bytes != null) {
      return Image.memory(
        bytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (_isInvalidPath(safePath)) {
      return _fallback();
    }

    if (safePath!.startsWith('http://') || safePath.startsWith('https://')) {
      return Image.network(
        safePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (safePath.startsWith('assets/')) {
      return Image.asset(
        safePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (kIsWeb) return _fallback();

    final file = File(safePath);
    if (!file.existsSync()) return _fallback();

    return Image.file(
      file,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  bool _isInvalidPath(String? value) {
    final path = value?.trim();
    return path == null ||
        path.isEmpty ||
        path.startsWith('file:///C:/flutter') ||
        path.contains('/packages/flutter/') ||
        path.contains('packages/flutter');
  }

  Widget _fallback() {
    return Image.asset(
      _placeholderImage,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: AppTheme.primaryLight,
        child: Icon(Icons.person, color: AppTheme.primary, size: iconSize),
      ),
    );
  }
}
