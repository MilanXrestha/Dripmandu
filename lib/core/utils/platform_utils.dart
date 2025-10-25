import 'dart:io' show Platform;

/// Checks if the current platform is a desktop platform (Windows, macOS, or Linux).
bool isDesktop() {
  return Platform.isWindows || Platform.isMacOS || Platform.isLinux;
}

/// Checks if the current platform is a mobile platform (Android or iOS).
bool isMobile() {
  return Platform.isAndroid || Platform.isIOS;
}
