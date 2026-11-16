import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';
import 'package:itqan/core/design_system/tokens.dart';
import 'package:itqan/core/design_system/widgets/app_button.dart';
import 'package:itqan/core/utils/app_snackbar.dart';
import 'package:itqan/l10n/app_localizations.dart';

/// Screen allowing teachers and admins to crop their profile picture
/// to a 1:1 square ratio before uploading it.
class ImageCropScreen extends StatefulWidget {
  final Uint8List imageBytes;
  final CropController? controller;

  const ImageCropScreen({super.key, required this.imageBytes, this.controller});

  @override
  State<ImageCropScreen> createState() => _ImageCropScreenState();
}

class _ImageCropScreenState extends State<ImageCropScreen> {
  late final CropController _controller;
  bool _isCropping = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? CropController();
  }

  void _onStatusChanged(CropStatus status) {
    if (!mounted) return;
    if (status == CropStatus.ready && !_isReady) {
      setState(() => _isReady = true);
    }
  }

  void _onCropped(CropResult result) {
    if (!mounted) return;

    switch (result) {
      case CropSuccess(:final croppedImage):
        Navigator.of(context).pop(croppedImage);
      case CropFailure():
        setState(() => _isCropping = false);
        final l10n = AppLocalizations.of(context);
        if (mounted && l10n != null) {
          AppSnackBar.showTopError(context, message: l10n.cropFailedError);
        }
    }
  }

  void _confirmCrop() {
    if (_isCropping || !_isReady) return;
    setState(() => _isCropping = true);
    _controller.crop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_isCropping,
      child: Scaffold(
        backgroundColor: AppColors.backgroundDark,
        appBar: AppBar(
          backgroundColor: AppColors.headerEmerald,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: l10n.cancel,
            onPressed: _isCropping ? null : () => Navigator.of(context).pop(),
          ),
          title: Text(
            l10n.cropImageTitle,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: l10n.resetCropAction,
              onPressed: (_isCropping || !_isReady)
                  ? null
                  : () => _controller.aspectRatio = 1.0,
            ),
            IconButton(
              icon: const Icon(Icons.check_rounded, color: AppColors.gold),
              tooltip: l10n.confirmCropAction,
              onPressed: (_isCropping || !_isReady) ? null : _confirmCrop,
            ),
          ],
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Instructions hint banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: AppColors.surfaceContainerDark,
                child: Row(
                  children: [
                    const Icon(
                      Icons.crop_square_rounded,
                      color: AppColors.gold,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.cropImageHint,
                        style: const TextStyle(
                          color: AppColors.textSecondaryDark,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Image cropper container
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Crop(
                      image: widget.imageBytes,
                      controller: _controller,
                      onCropped: _onCropped,
                      // interactive defaults to false: keeping entire image visible without forced scaleToCover
                      aspectRatio: 1.0, // Fixed 1:1 square aspect ratio
                      initialRectBuilder: InitialRectBuilder.withSizeAndRatio(
                        size: 0.85,
                        aspectRatio: 1.0,
                      ),
                      onStatusChanged: _onStatusChanged,
                      maskColor: Colors.black.withValues(alpha: 0.65),
                      baseColor: AppColors.backgroundDark,
                      cornerDotBuilder: (size, edgeAlignment) =>
                          const DotControl(color: AppColors.gold, padding: 4),
                      progressIndicator: const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.gold,
                          ),
                        ),
                      ),
                    ),

                    // Loading overlay when processing crop
                    if (_isCropping)
                      Container(
                        color: Colors.black54,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.gold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.cropProcessing,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Bottom control buttons bar
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.surfaceCardDark,
                  border: Border(top: BorderSide(color: AppColors.outlineDark)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l10n.cancel,
                        variant: AppButtonVariant.outlined,
                        onPressed: _isCropping
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton.filled(
                        label: l10n.confirmCropAction,
                        icon: const Icon(Icons.check_rounded, size: 20),
                        isLoading: _isCropping,
                        customColor: AppColors.primaryLight,
                        onPressed: (_isCropping || !_isReady)
                            ? null
                            : _confirmCrop,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
