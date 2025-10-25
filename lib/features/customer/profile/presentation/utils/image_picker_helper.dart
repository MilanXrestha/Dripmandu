import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../widgets/custom_cropper_screen.dart';

class ImagePickerHelper {
  static final ImagePicker _picker = ImagePicker();

  /// Pick and crop image from gallery or camera
  static Future<File?> pickAndCropImage({
    required BuildContext context,
    required ImageSource source,
  }) async {
    try {
      // Pick image
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile == null) {
        return null;
      }

      // Navigate to crop screen
      if (!context.mounted) return null;

      final croppedFile = await Navigator.push<File>(
        context,
        MaterialPageRoute(
          builder: (context) => CustomCropperScreen(
            imageFile: File(pickedFile.path),
          ),
        ),
      );

      if (croppedFile != null) {
        return croppedFile;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}