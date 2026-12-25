import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';

/// Centralized Image Cropper Helper for Sabhaya Parivar Application.
class AppImageCropper {
  /// Crop image with customizable cropStyle, aspectRatio, and theme-matched UI settings.
  static Future<CroppedFile?> cropImage({
    required String sourcePath,
    String? title,
    CropStyle cropStyle = CropStyle.rectangle,
    CropAspectRatio? aspectRatio,
    List<CropAspectRatioPreset>? uiPresets,
  }) async {
    try {
      return await ImageCropper().cropImage(
        sourcePath: sourcePath,
        aspectRatio: aspectRatio,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: title ?? 'Crop Image',
            toolbarColor: const Color(0xFF0646A8),
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: const Color(0xFF0646A8),
            statusBarLight: false,
            backgroundColor: Colors.black,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            cropStyle: cropStyle,
            aspectRatioPresets: uiPresets ??
                [
                  CropAspectRatioPreset.original,
                  CropAspectRatioPreset.square,
                  CropAspectRatioPreset.ratio16x9,
                  CropAspectRatioPreset.ratio4x3,
                ],
          ),
          IOSUiSettings(
            title: title ?? 'Crop Image',
            cropStyle: cropStyle,
            aspectRatioPresets: uiPresets ??
                [
                  CropAspectRatioPreset.original,
                  CropAspectRatioPreset.square,
                  CropAspectRatioPreset.ratio16x9,
                  CropAspectRatioPreset.ratio4x3,
                ],
          ),
        ],
      );
    } catch (e) {
      debugPrint('Error cropping image: $e');
      return null;
    }
  }
}
