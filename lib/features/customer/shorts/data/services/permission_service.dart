import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:device_info_plus/device_info_plus.dart';

/// Handles storage permissions across different Android versions
/// Android 13+ uses granular media permissions, older versions use storage
class PermissionService {
  /// Requests appropriate storage permission based on Android version
  /// Returns true if permission granted
  static Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;

    try {
      final androidVersion = await _getAndroidVersion();

      // Android 13+ (API 33+) - Use granular video permission
      if (androidVersion >= 33) {
        final videoStatus = await Permission.videos.request();
        return videoStatus.isGranted;
      }
      // Android 10-12 (API 29-32) - Use storage permission
      else if (androidVersion >= 29) {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
      // Android 9 and below (API 28 and below) - Use storage permission
      else {
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    } catch (e) {
      return false;
    }
  }

  /// Checks if storage permission is currently granted
  static Future<bool> hasStoragePermission() async {
    if (!Platform.isAndroid) return true;

    try {
      final androidVersion = await _getAndroidVersion();

      if (androidVersion >= 33) {
        return await Permission.videos.isGranted;
      } else {
        return await Permission.storage.isGranted;
      }
    } catch (e) {
      return false;
    }
  }

  /// Checks if user has permanently denied permission
  /// Requires opening app settings to grant
  static Future<bool> isPermissionPermanentlyDenied() async {
    if (!Platform.isAndroid) return false;

    try {
      final androidVersion = await _getAndroidVersion();

      if (androidVersion >= 33) {
        return await Permission.videos.isPermanentlyDenied;
      } else {
        return await Permission.storage.isPermanentlyDenied;
      }
    } catch (e) {
      return false;
    }
  }

  /// Opens system app settings for manual permission grant
  static Future<void> openAppSettings() async {
    await openAppSettings();
  }

  /// Retrieves Android SDK version number
  /// Used to determine appropriate permission strategy
  static Future<int> _getAndroidVersion() async {
    if (!Platform.isAndroid) return 0;

    try {
      final deviceInfo = DeviceInfoPlugin();
      final androidInfo = await deviceInfo.androidInfo;
      return androidInfo.version.sdkInt;
    } catch (e) {
      return 29; // Default to Android 10 if detection fails
    }
  }
}