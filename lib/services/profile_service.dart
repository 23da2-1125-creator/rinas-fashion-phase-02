import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import '../core/app_theme.dart';
import '../models/user_model.dart';
import '../screens/profile_crop_screen.dart';

bool isValidProfileImageUrl(String? url) {
  final value = url?.trim();
  final isValid = value != null &&
      value.isNotEmpty &&
      value.startsWith('https://firebasestorage.googleapis.com/');
  debugPrint('profileImageUrl validation result: $isValid for $value');
  return isValid;
}

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  User? get currentUser => _auth.currentUser;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _db.collection('users').doc(uid);

  String _storagePath(String uid) => 'users/$uid/profile/profile_image.jpg';

  Stream<Map<String, dynamic>?> currentUserProfileMapStream() {
    final user = currentUser;
    if (user == null) return Stream.value(null);

    // ignore: avoid_print
    print('UID: ${user.uid}');
    return _userDoc(user.uid).snapshots().map((doc) {
      final data = doc.data();
      final profileImageUrl =
          (data?['profileImageUrl'] as String?)?.trim() ?? '';
      debugPrint('firestore read profileImageUrl: $profileImageUrl');
      isValidProfileImageUrl(profileImageUrl);
      return data;
    });
  }

  Stream<AppUser?> currentUserProfileStream() {
    return currentUserProfileMapStream().map((data) {
      if (data == null) return null;
      return AppUser.fromMap(data);
    });
  }

  Future<AppUser?> getCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');

    // ignore: avoid_print
    print('UID: ${user.uid}');
    final doc = await _userDoc(user.uid).get();
    final data = doc.data();
    final profileImageUrl = (data?['profileImageUrl'] as String?)?.trim() ?? '';
    debugPrint('firestore read profileImageUrl: $profileImageUrl');
    isValidProfileImageUrl(profileImageUrl);
    if (data == null) return null;
    return AppUser.fromMap(data);
  }

  Future<void> showProfilePhotoOptions(BuildContext context) async {
    final action = await showModalBottomSheet<_ProfilePhotoAction>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 46,
                height: 4,
                decoration: BoxDecoration(
                  color: AppTheme.border,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Update Profile Photo',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 10),
              _PhotoOptionTile(
                icon: Icons.photo_camera_outlined,
                title: 'Take Photo',
                onTap: () => Navigator.pop(
                  sheetContext,
                  _ProfilePhotoAction.camera,
                ),
              ),
              _PhotoOptionTile(
                icon: Icons.photo_library_outlined,
                title: 'Choose from Gallery',
                onTap: () => Navigator.pop(
                  sheetContext,
                  _ProfilePhotoAction.gallery,
                ),
              ),
              _PhotoOptionTile(
                icon: Icons.delete_outline,
                title: 'Remove Photo',
                isDestructive: true,
                onTap: () => Navigator.pop(
                  sheetContext,
                  _ProfilePhotoAction.remove,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (action == null || !context.mounted) return;

    switch (action) {
      case _ProfilePhotoAction.camera:
        await _pickCropAndUpload(context, ImageSource.camera);
        break;
      case _ProfilePhotoAction.gallery:
        await _pickCropAndUpload(context, ImageSource.gallery);
        break;
      case _ProfilePhotoAction.remove:
        await removeProfilePhoto(context);
        break;
    }
  }

  Future<void> updateProfilePhoto(BuildContext context) {
    return showProfilePhotoOptions(context);
  }

  Future<void> pickProfilePhotoFromGallery(BuildContext context) {
    return _pickCropAndUpload(context, ImageSource.gallery);
  }

  Future<void> takeProfilePhoto(BuildContext context) {
    return _pickCropAndUpload(context, ImageSource.camera);
  }

  Future<void> _pickCropAndUpload(
    BuildContext context,
    ImageSource source,
  ) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('Please login again.');
      debugPrint('current uid: ${user.uid}');

      final pickedImage = await _picker.pickImage(
        source: source,
        imageQuality: 92,
      );
      if (pickedImage == null) return;

      debugPrint('selected image path: ${pickedImage.path}');
      final imageBytes = await pickedImage.readAsBytes();
      debugPrint('PICKED BYTES LENGTH: ${imageBytes.length}');
      if (imageBytes.isEmpty) {
        throw Exception('Selected image data was empty.');
      }

      if (!context.mounted) return;
      final croppedBytes = await Navigator.of(context).push<Uint8List>(
        MaterialPageRoute(
          builder: (_) => ProfileCropScreen(imageBytes: imageBytes),
        ),
      );

      if (croppedBytes == null || croppedBytes.isEmpty) {
        debugPrint('Crop cancelled or empty');
        return;
      }
      debugPrint(
        'CROPPED BYTES RETURNED TO SERVICE: ${croppedBytes.length}',
      );

      final downloadUrl = await uploadProfileImageBytes(croppedBytes);

      if (!context.mounted) return;
      if (!isValidProfileImageUrl(downloadUrl)) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo updated successfully')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile photo update failed: $e')),
      );
    }
  }

  Future<String> uploadProfileImageXFile({
    required XFile croppedImage,
  }) async {
    final bytes = await croppedImage.readAsBytes();
    return uploadProfileImageBytes(bytes);
  }

  @Deprecated('Use uploadProfileImageXFile or uploadProfileImageBytes.')
  Future<String> uploadProfileImage(dynamic imageFile) {
    if (imageFile is XFile) {
      return uploadProfileImageXFile(croppedImage: imageFile);
    }

    final path = imageFile.path as String?;
    if (path == null || path.trim().isEmpty) {
      throw Exception('Selected image file path was empty.');
    }

    return uploadProfileImageXFile(croppedImage: XFile(path));
  }

  Future<String> uploadProfileImageBytes(List<int> imageBytes) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');
    if (imageBytes.isEmpty) {
      throw Exception('Selected image data was empty.');
    }

    final uploadBytes = _prepareProfileJpeg(Uint8List.fromList(imageBytes));
    final storagePath = _storagePath(user.uid);
    final ref = _storage.ref().child(storagePath);

    debugPrint('CURRENT UID: ${user.uid}');
    debugPrint('STORAGE BUCKET: ${_storage.bucket}');
    debugPrint('UPLOAD PATH: $storagePath');
    debugPrint('UPLOAD BYTES LENGTH: ${uploadBytes.length}');
    debugPrint('upload method used: putData');

    try {
      debugPrint('UPLOAD STARTED');
      final uploadTask = ref.putData(
        uploadBytes,
        SettableMetadata(
          contentType: 'image/jpeg',
          cacheControl: 'public,max-age=3600',
          customMetadata: {'uid': user.uid},
        ),
      );

      final StreamSubscription<TaskSnapshot> sub =
          uploadTask.snapshotEvents.listen(
        (snapshot) {
          debugPrint(
            'UPLOAD STATE: ${snapshot.state} '
            '${snapshot.bytesTransferred}/${snapshot.totalBytes}',
          );
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('UPLOAD STREAM ERROR: $error');
          debugPrint('$stackTrace');
        },
      );

      late final TaskSnapshot snapshot;
      try {
        snapshot = await uploadTask;
      } finally {
        await sub.cancel();
      }
      debugPrint('UPLOAD COMPLETED');

      final downloadUrl = await snapshot.ref.getDownloadURL();
      debugPrint('DOWNLOAD URL: $downloadUrl');
      // ignore: avoid_print
      print('Profile image download URL: $downloadUrl');

      if (!isValidProfileImageUrl(downloadUrl)) {
        throw Exception('Firebase Storage returned an invalid download URL.');
      }

      await updateProfileImageUrl(downloadUrl);
      debugPrint('FIRESTORE UPDATE SUCCESS');
      return downloadUrl;
    } on FirebaseException catch (e, st) {
      debugPrint('FIREBASE STORAGE ERROR');
      debugPrint('code: ${e.code}');
      debugPrint('message: ${e.message}');
      debugPrint('$st');
      throw Exception(
        'Firebase Storage upload failed: ${e.code} ${e.message}',
      );
    } catch (e, st) {
      debugPrint('PROFILE UPLOAD FAILED: $e');
      debugPrint('$st');
      rethrow;
    }
  }

  Uint8List _prepareProfileJpeg(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      debugPrint('IMAGE COMPRESSION SKIPPED: decode failed');
      return bytes;
    }

    final resized = img.copyResize(
      decoded,
      width: 512,
      interpolation: img.Interpolation.cubic,
    );

    return Uint8List.fromList(img.encodeJpg(resized, quality: 86));
  }

  Future<void> updateProfileImageUrl(String url) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');

    final imageUrl = url.trim();
    final validImageUrl = isValidProfileImageUrl(imageUrl);
    if (imageUrl.isNotEmpty && !validImageUrl) {
      throw Exception(
        'profileImageUrl must be a Firebase Storage download URL.',
      );
    }

    await _userDoc(user.uid).set({
      'uid': user.uid,
      'email': user.email ?? '',
      'profileImageUrl': imageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    debugPrint('firestore update success: users/${user.uid}/profileImageUrl');
  }

  Future<void> updateUserName(String name) async {
    final user = currentUser;
    if (user == null) throw Exception('Please login again.');

    await _userDoc(user.uid).set({
      'uid': user.uid,
      'name': name.trim(),
      'email': user.email ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> removeProfilePhoto(BuildContext context) async {
    try {
      final user = currentUser;
      if (user == null) throw Exception('Please login again.');

      if (!context.mounted) return;
      await _withLoading(context, () async {
        final storagePath = _storagePath(user.uid);
        final ref = _storage.ref().child(storagePath);
        try {
          await ref.delete();
          debugPrint('Storage profile photo deleted: $storagePath');
        } on FirebaseException catch (e) {
          debugPrint('Storage profile photo delete skipped: ${e.code}');
        }

        await updateProfileImageUrl('');
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile photo removed')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove profile photo: $e')),
      );
    }
  }

  Future<T> _withLoading<T>(
    BuildContext context,
    Future<T> Function() task,
  ) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    try {
      return await task();
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserProfileStream() {
    final user = currentUser;
    if (user == null) return const Stream.empty();
    return _userDoc(user.uid).snapshots();
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final user = currentUser;
    if (user == null) return null;
    final doc = await _userDoc(user.uid).get();
    return doc.data();
  }
}

enum _ProfilePhotoAction { camera, gallery, remove }

class _PhotoOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isDestructive;

  const _PhotoOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? Colors.redAccent : AppTheme.text;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: isDestructive
            ? Colors.redAccent.withValues(alpha: .12)
            : AppTheme.primaryLight,
        child: Icon(
          icon,
          color: isDestructive ? Colors.redAccent : AppTheme.primary,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(color: color, fontWeight: FontWeight.w800),
      ),
      onTap: onTap,
    );
  }
}
