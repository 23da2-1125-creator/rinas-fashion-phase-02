import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

import '../core/app_theme.dart';

class ProfileCropScreen extends StatefulWidget {
  final Uint8List imageBytes;

  const ProfileCropScreen({
    super.key,
    required this.imageBytes,
  });

  @override
  State<ProfileCropScreen> createState() => _ProfileCropScreenState();
}

class _ProfileCropScreenState extends State<ProfileCropScreen> {
  CropController _cropController = CropController();
  Key _cropKey = UniqueKey();
  bool _isCropping = false;
  bool _isCropReady = false;

  void _stopSavingWithMessage(String message) {
    if (!mounted) return;
    setState(() => _isCropping = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _handleCropResult(CropResult result) async {
    if (!mounted) return;
    debugPrint('ON CROPPED CALLBACK CALLED');

    if (result is CropFailure) {
      debugPrint('CROP FAILED: ${result.cause}');
      debugPrint('${result.stackTrace}');
      _stopSavingWithMessage('Crop failed: ${result.cause}');
      return;
    }

    if (result is! CropSuccess) {
      _stopSavingWithMessage('Crop failed. Please try another photo.');
      return;
    }

    debugPrint('CROP SUCCESS BYTES: ${result.croppedImage.length}');
    final croppedBytes = result.croppedImage;
    if (croppedBytes.isEmpty) {
      _stopSavingWithMessage('Cropped image is empty. Please try again.');
      return;
    }
    Navigator.pop(context, croppedBytes);
  }

  void _resetCropper() {
    if (_isCropping) return;
    setState(() {
      _cropController = CropController();
      _cropKey = UniqueKey();
      _isCropReady = false;
    });
  }

  void _cropAndReturn() {
    if (_isCropping || !_isCropReady) return;
    debugPrint('CROP BUTTON PRESSED');
    setState(() => _isCropping = true);
    _cropController.cropCircle();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isCropping,
      child: Scaffold(
        backgroundColor: AppTheme.bg,
        appBar: AppBar(
          title: const Text('Crop Profile Photo'),
          leading: IconButton(
            onPressed: _isCropping ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
          ),
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Adjust your photo',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.text,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Pinch, scroll, or drag to position your face inside the circle.',
                                style: TextStyle(
                                  color: AppTheme.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Container(
                                height: MediaQuery.sizeOf(context).width < 600
                                    ? 430
                                    : 520,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(26),
                                  border: Border.all(color: AppTheme.border),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primary.withValues(
                                        alpha: .08,
                                      ),
                                      blurRadius: 28,
                                      offset: const Offset(0, 14),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Crop(
                                    key: _cropKey,
                                    image: widget.imageBytes,
                                    controller: _cropController,
                                    aspectRatio: 1,
                                    withCircleUi: true,
                                    interactive: true,
                                    maskColor: Colors.black.withValues(
                                      alpha: .48,
                                    ),
                                    baseColor: AppTheme.primaryLight,
                                    radius: 20,
                                    progressIndicator: const Center(
                                      child: CircularProgressIndicator(
                                        color: AppTheme.primary,
                                      ),
                                    ),
                                    onStatusChanged: (status) {
                                      if (!mounted) return;
                                      setState(
                                        () => _isCropReady =
                                            status == CropStatus.ready,
                                      );
                                    },
                                    onCropped: _handleCropResult,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(color: AppTheme.border),
                      ),
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: _isCropping
                                    ? null
                                    : () => Navigator.pop(context),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppTheme.text,
                                  side: const BorderSide(
                                    color: AppTheme.border,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            IconButton.filledTonal(
                              onPressed: _isCropping ? null : _resetCropper,
                              tooltip: 'Reset',
                              icon: const Icon(Icons.refresh_rounded),
                              style: IconButton.styleFrom(
                                backgroundColor: AppTheme.primaryLight,
                                foregroundColor: AppTheme.primary,
                                fixedSize: const Size(52, 52),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton.icon(
                                onPressed: _isCropping || !_isCropReady
                                    ? null
                                    : _cropAndReturn,
                                icon: _isCropping
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.check_rounded),
                                label: Text(
                                  _isCropping ? 'Cropping...' : 'Crop & Save',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  textStyle: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (_isCropping)
                Positioned.fill(
                  child: Container(
                    color: Colors.white.withValues(alpha: .55),
                    child: const Center(
                      child: CircularProgressIndicator(
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
