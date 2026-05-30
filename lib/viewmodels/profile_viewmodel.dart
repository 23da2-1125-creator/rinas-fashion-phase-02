import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/user_model.dart';
import '../services/profile_service.dart';

class ProfileViewModel extends ChangeNotifier {
  bool isLoading = false;
  bool isImageUploading = false;
  String? errorMessage;

  Stream<AppUser?> currentUserProfileStream() {
    return ProfileService.instance.currentUserProfileStream();
  }

  Future<AppUser?> getCurrentUserProfile() async {
    return _run<AppUser?>(
      loading: true,
      task: ProfileService.instance.getCurrentUserProfile,
    );
  }

  Future<void> showPhotoOptions(BuildContext context) async {
    await _run<void>(
      imageUploading: true,
      task: () => ProfileService.instance.showProfilePhotoOptions(context),
    );
  }

  Future<void> pickImageFromGallery(BuildContext context) async {
    await _run<void>(
      imageUploading: true,
      task: () => ProfileService.instance.pickProfilePhotoFromGallery(context),
    );
  }

  Future<void> takeImageFromCamera(BuildContext context) async {
    await _run<void>(
      imageUploading: true,
      task: () => ProfileService.instance.takeProfilePhoto(context),
    );
  }

  Future<String> uploadProfileImageXFile(XFile imageFile) async {
    return _run<String>(
      imageUploading: true,
      task: () => ProfileService.instance.uploadProfileImageXFile(
        croppedImage: imageFile,
      ),
    );
  }

  Future<void> updateProfileImageUrl(String url) async {
    await _run<void>(
      imageUploading: true,
      task: () => ProfileService.instance.updateProfileImageUrl(url),
    );
  }

  Future<void> updateUserName(String name) async {
    await _run<void>(
      loading: true,
      task: () => ProfileService.instance.updateUserName(name),
    );
  }

  Future<T> _run<T>({
    required Future<T> Function() task,
    bool loading = false,
    bool imageUploading = false,
  }) async {
    _setState(loading: loading, imageUploading: imageUploading);
    try {
      final result = await task();
      errorMessage = null;
      return result;
    } catch (e) {
      errorMessage = e.toString();
      rethrow;
    } finally {
      _setState(loading: false, imageUploading: false);
    }
  }

  void _setState({
    required bool loading,
    required bool imageUploading,
  }) {
    isLoading = loading;
    isImageUploading = imageUploading;
    notifyListeners();
  }
}
