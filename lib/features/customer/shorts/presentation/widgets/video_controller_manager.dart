import 'package:video_player/video_player.dart';

/// Manages video player controllers to prevent memory leaks
/// Implements LRU (Least Recently Used) caching strategy
/// Keeps only 3 controllers alive simultaneously (like TikTok/Instagram)
class VideoControllerManager {
  static final VideoControllerManager _instance = VideoControllerManager._();
  factory VideoControllerManager() => _instance;
  VideoControllerManager._();

  /// Map of active video controllers keyed by video ID
  final Map<String, VideoPlayerController> _controllers = {};

  /// Tracks which controllers have been disposed
  final Map<String, bool> _isDisposed = {};

  /// List tracking access order for LRU eviction
  final List<String> _accessOrder = [];

  /// Maximum number of controllers to keep in memory
  static const int _maxControllers = 3;

  /// Retrieves controller for video ID
  /// Returns null if controller has been disposed
  VideoPlayerController? getController(String videoId) {
    if (_controllers.containsKey(videoId)) {
      // Check if controller was disposed externally
      if (_isDisposed[videoId] == true) {
        _controllers.remove(videoId);
        _isDisposed.remove(videoId);
        _accessOrder.remove(videoId);
        return null;
      }

      _updateAccessOrder(videoId);
      return _controllers[videoId];
    }
    return null;
  }

  /// Adds new controller to pool
  /// Enforces maximum controller limit by disposing oldest
  void addController(String videoId, VideoPlayerController controller) {
    // Remove existing controller if present
    if (_controllers.containsKey(videoId)) {
      removeController(videoId);
    }

    // Dispose excess controllers before adding
    _enforceLimit();

    _controllers[videoId] = controller;
    _isDisposed[videoId] = false;
    _updateAccessOrder(videoId);
  }

  /// Removes and disposes specific controller
  void removeController(String videoId) {
    final controller = _controllers.remove(videoId);
    if (controller != null && _isDisposed[videoId] != true) {
      try {
        controller.pause();
        controller.dispose();
        _isDisposed[videoId] = true;
      } catch (e) {
        // Silently handle disposal errors
      }
    }
    _accessOrder.remove(videoId);
  }

  /// Updates access order for LRU tracking
  /// Moves accessed video to end of list (most recent)
  void _updateAccessOrder(String videoId) {
    _accessOrder.remove(videoId);
    _accessOrder.add(videoId);
  }

  /// Enforces maximum controller limit
  /// Disposes oldest controllers while preserving recently used ones
  void _enforceLimit() {
    while (_controllers.length >= _maxControllers && _accessOrder.isNotEmpty) {
      final oldestId = _accessOrder.first;

      // Don't dispose recently accessed controllers
      final recentlyUsed = _accessOrder.length > 3
          ? _accessOrder.sublist(_accessOrder.length - 3)
          : _accessOrder;

      if (!recentlyUsed.contains(oldestId)) {
        removeController(oldestId);
      } else {
        break;
      }
    }
  }

  /// Clears all controllers from memory
  void clear() {
    for (var entry in _controllers.entries) {
      if (_isDisposed[entry.key] != true) {
        try {
          entry.value.pause();
          entry.value.dispose();
        } catch (e) {
          // Silently handle disposal errors
        }
      }
    }
    _controllers.clear();
    _isDisposed.clear();
    _accessOrder.clear();
  }

  /// Returns count of active controllers
  int get activeCount => _controllers.length;
}