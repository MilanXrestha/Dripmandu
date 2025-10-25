import 'dart:collection';
import '../../domain/entities/download_item_entity.dart';
import '../models/download_item_model.dart';

/// Manages download queue with priority sorting and state tracking
/// Handles concurrent download limits and pause/resume logic
class DownloadQueueManager {
  /// Priority queue for pending downloads
  final _queue = Queue<DownloadItemModel>();

  /// Set of downloads currently being processed
  final Set<String> _activeDownloadIds = {};

  /// Set of downloads explicitly paused by user
  final Set<String> _pausedDownloadIds = {};

  /// Adds download to queue based on priority
  /// Skips paused downloads to prevent automatic resumption
  void enqueue(DownloadItemModel download) {
    // Prevent enqueueing paused downloads
    if (download.status == DownloadStatus.paused) {
      return;
    }

    // Check if download is in paused set
    if (_pausedDownloadIds.contains(download.id)) {
      return;
    }

    // Remove existing instance if present
    _queue.removeWhere((d) => d.id == download.id);

    // Re-sort queue with new item
    final list = _queue.toList();
    list.add(download);
    list.sort(_comparePriority);

    _queue.clear();
    _queue.addAll(list);
  }

  /// Removes and returns next download from queue
  /// Skips paused downloads automatically
  DownloadItemModel? dequeue() {
    while (_queue.isNotEmpty) {
      final download = _queue.removeFirst();

      // Skip downloads that are paused
      if (_pausedDownloadIds.contains(download.id)) {
        continue;
      }

      _activeDownloadIds.add(download.id);
      _pausedDownloadIds.remove(download.id);
      return download;
    }

    return null;
  }

  /// Compares downloads by priority and creation time
  /// Higher priority downloads are processed first
  static int _comparePriority(DownloadItemModel a, DownloadItemModel b) {
    final priorityDiff = b.priority.index - a.priority.index;
    if (priorityDiff != 0) return priorityDiff;
    return a.createdAt.compareTo(b.createdAt);
  }

  /// Marks download as completed and removes from active set
  void markCompleted(String downloadId) {
    _activeDownloadIds.remove(downloadId);
    _pausedDownloadIds.remove(downloadId);
  }

  /// Marks download as paused and removes from queue
  void markPaused(String downloadId) {
    _activeDownloadIds.remove(downloadId);
    _pausedDownloadIds.add(downloadId);
    _queue.removeWhere((d) => d.id == downloadId);
  }

  /// Marks download as resumed and removes pause flag
  void markResumed(String downloadId) {
    _pausedDownloadIds.remove(downloadId);
  }

  /// Checks if queue has pending downloads
  bool get hasNext => _queue.isNotEmpty;

  /// Returns count of active downloads
  int get activeCount => _activeDownloadIds.length;

  /// Returns count of queued downloads
  int get queuedCount => _queue.length;

  /// Returns count of paused downloads
  int get pausedCount => _pausedDownloadIds.length;

  /// Returns list of all queued downloads
  List<DownloadItemModel> getQueuedDownloads() {
    return _queue.toList();
  }

  /// Clears all queue data
  void clear() {
    _queue.clear();
    _activeDownloadIds.clear();
    _pausedDownloadIds.clear();
  }

  /// Removes specific download from queue
  void remove(String downloadId) {
    _queue.removeWhere((d) => d.id == downloadId);
    _activeDownloadIds.remove(downloadId);
  }
}
