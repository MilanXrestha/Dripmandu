import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/download_item_entity.dart';
import '../datasources/local/download_local_datasource.dart';
import '../datasources/local/shorts_local_datasource.dart';
import '../models/download_item_model.dart';
import 'download_queue_manager.dart';

/// Core download service managing concurrent downloads with queue system
/// Implements background downloads, notifications, and resume capability
class DownloadService {
  final DownloadLocalDataSource localDataSource;
  final ShortsLocalDataSource shortsLocalDataSource;
  final Dio dio;

  /// Queue manager for handling download priorities
  final DownloadQueueManager _queueManager = DownloadQueueManager();

  /// Plugin for local notifications
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  bool _notificationsInitialized = false;

  /// Platform channel for foreground service on Android
  static const MethodChannel _platform = MethodChannel(
    'com.ecommerce.quickcart/downloads',
  );
  bool _foregroundServiceActive = false;

  /// Map of active download cancel tokens for interruption
  final Map<String, CancelToken> _activeDownloads = {};

  /// Streams for real-time download progress updates
  final Map<String, BehaviorSubject<DownloadItemEntity>> _downloadStreams = {};

  /// Set of downloads explicitly paused by user
  final Set<String> _intentionallyPaused = {};

  /// Maximum number of simultaneous downloads
  static const int _maxConcurrentDownloads = 2;

  /// Maximum retry attempts for failed downloads
  static const int _maxRetries = 3;

  /// Initial backoff delay in milliseconds for retries
  static const int _initialBackoffMs = 1000;

  /// Throttling for notification updates
  final Map<String, DateTime> _lastNotificationUpdate = {};
  static const Duration _notificationUpdateInterval = Duration(seconds: 1);

  DownloadService({
    required this.localDataSource,
    required this.shortsLocalDataSource,
    required this.dio,
  }) {
    _initializeNotifications();
  }

  /// Initializes local notification channels for download progress
  Future<void> _initializeNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );
      const iosSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _notificationsPlugin.initialize(initSettings);

      // Create Android notification channel for downloads
      if (Platform.isAndroid) {
        const downloadChannel = AndroidNotificationChannel(
          'downloads',
          'Downloads',
          description: 'Video download progress',
          importance: Importance.low,
          showBadge: false,
        );

        await _notificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >()
            ?.createNotificationChannel(downloadChannel);
      }

      _notificationsInitialized = true;
    } catch (e) {
      // Silently handle notification initialization failures
    }
  }

  /// Determines appropriate download directory based on platform
  /// Attempts public Downloads folder on Android, falls back to app directory
  Future<String> _getDownloadDirectory() async {
    try {
      if (Platform.isAndroid) {
        try {
          // Attempt to use public Downloads directory
          final directory = Directory(
            '/storage/emulated/0/Download/QuickCart/Shorts',
          );
          if (!await directory.exists()) {
            await directory.create(recursive: true);
          }

          // Test write permissions
          final testFile = File('${directory.path}/.test');
          await testFile.writeAsString('test');
          await testFile.delete();

          return directory.path;
        } catch (e) {
          // Fall through to app directory if public access fails
        }
      }

      // Use app-specific directory as fallback
      final appDir = await getApplicationDocumentsDirectory();
      final directory = Directory('${appDir.path}/shorts_downloads');
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      return directory.path;
    } catch (e) {
      rethrow;
    }
  }

  /// Starts Android foreground service to prevent download interruption
  Future<void> _startForegroundService() async {
    if (_foregroundServiceActive) return;
    try {
      await _platform.invokeMethod('startForegroundService');
      _foregroundServiceActive = true;
    } catch (e) {
      // Platform-specific features may not be available
    }
  }

  /// Stops Android foreground service when all downloads complete
  Future<void> _stopForegroundService() async {
    if (!_foregroundServiceActive) return;
    try {
      await _platform.invokeMethod('stopForegroundService');
      _foregroundServiceActive = false;
    } catch (e) {
      // Silently handle service stop errors
    }
  }

  /// Shows download progress notification with throttling
  /// Updates are limited to prevent excessive notification spam
  Future<void> _showNotification({
    required int id,
    required String title,
    required String body,
    int? progress,
    int? maxProgress,
    bool ongoing = false,
  }) async {
    if (!_notificationsInitialized) return;

    // Throttle notification updates to once per second
    final key = id.toString();
    final lastUpdate = _lastNotificationUpdate[key];
    if (lastUpdate != null &&
        DateTime.now().difference(lastUpdate) < _notificationUpdateInterval &&
        progress != null &&
        progress < 100) {
      return;
    }
    _lastNotificationUpdate[key] = DateTime.now();

    try {
      final androidDetails = AndroidNotificationDetails(
        'downloads',
        'Downloads',
        channelDescription: 'Video download progress',
        importance: Importance.low,
        priority: Priority.low,
        showWhen: true,
        showProgress: progress != null && maxProgress != null,
        progress: progress ?? 0,
        maxProgress: maxProgress ?? 100,
        onlyAlertOnce: true,
        playSound: progress == null || progress >= 100,
        enableVibration: progress == null || progress >= 100,
        ongoing: ongoing,
        autoCancel: !ongoing,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      final details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notificationsPlugin.show(id, title, body, details);
    } catch (e) {
      // Silently handle notification errors
    }
  }

  /// Enqueues a new download and starts processing
  /// Returns unique download ID for tracking
  Future<String> enqueueDownload({
    required String shortId,
    required String videoUrl,
    required String title,
    String thumbnailUrl = '',
    DownloadPriority priority = DownloadPriority.normal,
  }) async {
    try {
      final downloadId = const Uuid().v4();

      final download = DownloadItemModel(
        id: downloadId,
        shortId: shortId,
        title: title,
        thumbnailUrl: thumbnailUrl,
        videoUrl: videoUrl,
        status: DownloadStatus.queued,
        priority: priority,
        createdAt: DateTime.now(),
      );

      // Persist download to local storage
      await localDataSource.saveDownload(download);

      // Create stream for real-time progress updates
      _downloadStreams[downloadId] = BehaviorSubject<DownloadItemEntity>.seeded(
        download,
      );

      // Add to priority queue
      _queueManager.enqueue(download);

      // Ensure foreground service is running
      await _startForegroundService();

      // Show initial queued notification
      await _showNotification(
        id: downloadId.hashCode,
        title: 'Queued',
        body: title,
        progress: 0,
        maxProgress: 100,
        ongoing: true,
      );

      // Start processing queue
      _processQueue();

      return downloadId;
    } catch (e) {
      rethrow;
    }
  }

  /// Processes download queue respecting concurrent download limit
  Future<void> _processQueue() async {
    while (_queueManager.hasNext &&
        _queueManager.activeCount < _maxConcurrentDownloads) {
      final download = _queueManager.dequeue();
      if (download == null) break;

      // Skip intentionally paused downloads
      if (_intentionallyPaused.contains(download.id)) {
        continue;
      }

      unawaited(_startDownload(download.id));
    }

    // Stop foreground service when queue is empty
    if (_queueManager.activeCount == 0 && _queueManager.queuedCount == 0) {
      await _stopForegroundService();
    }
  }

  /// Executes actual download with resume capability and progress tracking
  /// Implements chunked download with temporary file for atomic completion
  Future<void> _startDownload(String downloadId) async {
    DownloadItemModel? download;
    RandomAccessFile? tempFile;

    try {
      final downloadEntity = await localDataSource.getDownloadById(downloadId);
      if (downloadEntity == null) {
        _queueManager.markCompleted(downloadId);
        return;
      }

      // Check if download is paused
      if (_intentionallyPaused.contains(downloadId)) {
        _queueManager.markCompleted(downloadId);
        return;
      }

      download = _ensureModel(downloadEntity);

      final downloadDir = await _getDownloadDirectory();

      // Determine or create file path
      String filePath;
      if (download.localPath != null && download.localPath!.isNotEmpty) {
        filePath = download.localPath!;
      } else {
        final fileName =
            '${download.shortId}_${DateTime.now().millisecondsSinceEpoch}.mp4';
        filePath = '$downloadDir/$fileName';
      }

      final tempFilePath = '$filePath.download';
      final tempFileObj = File(tempFilePath);

      // Check for existing partial download
      int startByte = 0;
      if (await tempFileObj.exists()) {
        startByte = await tempFileObj.length();
      }

      final previousTotalBytes = download.totalBytes;

      // Calculate initial progress from partial download
      double initialProgress = 0.0;
      if (previousTotalBytes > 0 && startByte > 0) {
        initialProgress = startByte / previousTotalBytes;
      }

      // Update download status to downloading
      download = _ensureModel(
        download.copyWith(
          status: DownloadStatus.downloading,
          startedAt: download.startedAt ?? DateTime.now(),
          localPath: filePath,
          downloadedBytes: startByte,
          totalBytes: previousTotalBytes > 0 ? previousTotalBytes : 0,
          progress: initialProgress,
        ),
      );
      await _updateDownload(download);

      final initialProgressPercent = (initialProgress * 100).toInt();
      await _showNotification(
        id: downloadId.hashCode,
        title: startByte > 0 ? 'Resuming' : 'Downloading',
        body: startByte > 0
            ? '${download.title} - $initialProgressPercent%'
            : download.title,
        progress: initialProgressPercent,
        maxProgress: 100,
        ongoing: true,
      );

      final cancelToken = CancelToken();
      _activeDownloads[downloadId] = cancelToken;

      // Open temp file in append mode for resume support
      tempFile = await tempFileObj.open(mode: FileMode.writeOnlyAppend);

      // Download with range header for resume capability
      final response = await dio.get<ResponseBody>(
        download.videoUrl,
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.stream,
          receiveTimeout: const Duration(minutes: 10),
          sendTimeout: const Duration(minutes: 10),
          headers: {
            'User-Agent':
                'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
            'Accept': '*/*',
            'Connection': 'keep-alive',
            if (startByte > 0) 'Range': 'bytes=$startByte-',
          },
        ),
      );

      final stream = response.data!.stream;
      final contentLength = response.headers.value('content-length');
      final int? totalBytes = contentLength != null
          ? int.tryParse(contentLength)
          : null;

      final actualTotalBytes = totalBytes != null
          ? (startByte + totalBytes)
          : 0;

      int receivedBytes = startByte;
      int progressUpdate = 0;

      // Stream download chunks and write to file
      await for (final chunk in stream) {
        // Check for user-initiated pause
        if (_intentionallyPaused.contains(downloadId)) {
          break;
        }

        // Write chunk to temporary file
        await tempFile!.writeFrom(chunk);
        receivedBytes += chunk.length;

        // Update progress every 1%
        if (actualTotalBytes > 0) {
          final progress = receivedBytes / actualTotalBytes;
          final progressPercent = (progress * 100).toInt();

          if (progressPercent > progressUpdate) {
            progressUpdate = progressPercent;

            final currentDownload = await localDataSource.getDownloadById(
              downloadId,
            );
            if (currentDownload == null) break;

            final updatedDownload = _ensureModel(
              currentDownload.copyWith(
                progress: progress,
                downloadedBytes: receivedBytes,
                totalBytes: actualTotalBytes,
              ),
            );

            await _updateDownload(updatedDownload);

            // Show notification every 5%
            if (progressPercent % 5 == 0) {
              await _showNotification(
                id: downloadId.hashCode,
                title: 'Downloading',
                body: '${download.title} - $progressPercent%',
                progress: progressPercent,
                maxProgress: 100,
                ongoing: true,
              );
            }
          }
        }
      }

      // Close and flush file
      await tempFile?.flush();
      await tempFile?.close();
      tempFile = null;

      // Check if download was paused during stream
      if (_intentionallyPaused.contains(downloadId)) {
        _activeDownloads.remove(downloadId);
        _queueManager.markCompleted(downloadId);
        return;
      }

      // Move temp file to final location
      if (await tempFileObj.exists()) {
        await tempFileObj.rename(filePath);
      }

      // Mark download as completed
      final completedDownload = _ensureModel(
        download.copyWith(
          status: DownloadStatus.completed,
          progress: 1.0,
          localPath: filePath,
          completedAt: DateTime.now(),
        ),
      );

      await _updateDownload(completedDownload);
      await shortsLocalDataSource.markAsDownloaded(download.shortId, filePath);

      await _showNotification(
        id: downloadId.hashCode,
        title: 'Download Complete',
        body: download.title,
        ongoing: false,
      );

      _activeDownloads.remove(downloadId);
      _intentionallyPaused.remove(downloadId);
    } on DioException catch (e) {
      await tempFile?.close();

      // Don't retry if user paused
      if (_intentionallyPaused.contains(downloadId)) {
        _activeDownloads.remove(downloadId);
        _queueManager.markCompleted(downloadId);
        return;
      }

      if (download != null) {
        await _handleDownloadError(download, e.toString());
      }

      _activeDownloads.remove(downloadId);
    } catch (e) {
      await tempFile?.close();

      // Don't retry if user paused
      if (_intentionallyPaused.contains(downloadId)) {
        _activeDownloads.remove(downloadId);
        _queueManager.markCompleted(downloadId);
        return;
      }

      if (download != null) {
        await _handleDownloadError(download, e.toString());
      }

      _activeDownloads.remove(downloadId);
    } finally {
      await tempFile?.close();

      if (!_intentionallyPaused.contains(downloadId)) {
        _queueManager.markCompleted(downloadId);
        _processQueue();
      }
    }
  }

  /// Handles download errors with exponential backoff retry strategy
  Future<void> _handleDownloadError(
    DownloadItemModel download,
    String error,
  ) async {
    if (download.retryCount < _maxRetries) {
      // Calculate exponential backoff delay
      final backoffMs = _initialBackoffMs * (1 << download.retryCount);

      await Future.delayed(Duration(milliseconds: backoffMs));

      final retryDownload = _ensureModel(
        download.copyWith(
          status: DownloadStatus.queued,
          retryCount: download.retryCount + 1,
        ),
      );

      await _updateDownload(retryDownload);
      _queueManager.enqueue(retryDownload);
      _processQueue();
    } else {
      // Mark as failed after max retries
      final failedDownload = _ensureModel(
        download.copyWith(status: DownloadStatus.failed, errorMessage: error),
      );

      await _updateDownload(failedDownload);

      await _showNotification(
        id: download.id.hashCode,
        title: '❌ Download Failed',
        body: download.title,
        ongoing: false,
      );
    }
  }

  /// Pauses an active download
  /// Cancels network request and marks download as paused
  Future<void> pauseDownload(String downloadId) async {
    try {
      _intentionallyPaused.add(downloadId);

      // Small delay to ensure pause flag is set
      await Future.delayed(const Duration(milliseconds: 50));

      // Cancel active download request
      final cancelToken = _activeDownloads[downloadId];
      if (cancelToken != null && !cancelToken.isCancelled) {
        cancelToken.cancel('Paused by user');
      }

      final downloadEntity = await localDataSource.getDownloadById(downloadId);
      if (downloadEntity != null) {
        final download = _ensureModel(
          downloadEntity.copyWith(status: DownloadStatus.paused),
        );
        await _updateDownload(download);

        await _showNotification(
          id: downloadId.hashCode,
          title: '⏸️ Paused',
          body: download.title,
          ongoing: false,
        );
      }

      _activeDownloads.remove(downloadId);
      _queueManager.remove(downloadId);
      _queueManager.markPaused(downloadId);
    } catch (e) {
      _intentionallyPaused.add(downloadId);
      rethrow;
    }
  }

  /// Resumes a paused download
  /// Re-queues download and restarts processing
  Future<void> resumeDownload(String downloadId) async {
    try {
      _intentionallyPaused.remove(downloadId);

      final downloadEntity = await localDataSource.getDownloadById(downloadId);
      if (downloadEntity == null) {
        return;
      }

      // Validate download is actually paused
      if (downloadEntity.status != DownloadStatus.paused) {
        return;
      }

      final download = _ensureModel(
        downloadEntity.copyWith(status: DownloadStatus.queued, retryCount: 0),
      );
      await _updateDownload(download);

      await _showNotification(
        id: downloadId.hashCode,
        title: '▶️ Resuming',
        body: download.title,
        ongoing: true,
      );

      _queueManager.markResumed(downloadId);
      _queueManager.enqueue(download);
      await _startForegroundService();

      // Small delay before processing to ensure state is updated
      await Future.delayed(const Duration(milliseconds: 100));
      _processQueue();
    } catch (e) {
      rethrow;
    }
  }

  /// Cancels a download and removes temporary files
  Future<void> cancelDownload(String downloadId) async {
    try {
      _intentionallyPaused.remove(downloadId);

      // Cancel active network request
      final cancelToken = _activeDownloads[downloadId];
      if (cancelToken != null && !cancelToken.isCancelled) {
        cancelToken.cancel('Cancelled by user');
      }

      final downloadEntity = await localDataSource.getDownloadById(downloadId);
      if (downloadEntity != null) {
        // Remove temporary and final files
        if (downloadEntity.localPath != null) {
          final tempFile = File('${downloadEntity.localPath}.download');
          if (await tempFile.exists()) {
            await tempFile.delete();
          }

          final file = File(downloadEntity.localPath!);
          if (await file.exists()) {
            await file.delete();
          }
        }

        final download = _ensureModel(
          downloadEntity.copyWith(status: DownloadStatus.cancelled),
        );
        await _updateDownload(download);

        await _showNotification(
          id: downloadId.hashCode,
          title: '🚫 Cancelled',
          body: download.title,
          ongoing: false,
        );
      }

      _activeDownloads.remove(downloadId);
      _queueManager.remove(downloadId);
    } catch (e) {
      rethrow;
    }
  }

  /// Retries a failed download
  /// Resets retry count and re-queues
  Future<void> retryDownload(String downloadId) async {
    try {
      _intentionallyPaused.remove(downloadId);

      final downloadEntity = await localDataSource.getDownloadById(downloadId);
      if (downloadEntity == null) return;

      final download = _ensureModel(
        downloadEntity.copyWith(
          status: DownloadStatus.queued,
          retryCount: 0,
          errorMessage: null,
        ),
      );
      await _updateDownload(download);

      await _showNotification(
        id: downloadId.hashCode,
        title: '🔄 Retrying',
        body: download.title,
        ongoing: true,
      );

      _queueManager.enqueue(download);
      await _startForegroundService();
      _processQueue();
    } catch (e) {
      rethrow;
    }
  }

  /// Creates or retrieves a stream for watching download progress
  Stream<DownloadItemEntity> watchDownload(String downloadId) {
    if (!_downloadStreams.containsKey(downloadId)) {
      _downloadStreams[downloadId] = BehaviorSubject<DownloadItemEntity>();

      // Load initial state
      localDataSource.getDownloadById(downloadId).then((download) {
        if (download != null && _downloadStreams.containsKey(downloadId)) {
          _downloadStreams[downloadId]!.add(download);
        }
      });
    }
    return _downloadStreams[downloadId]!.stream;
  }

  /// Formats bytes to human-readable string
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    var size = bytes.toDouble();

    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }

    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  /// Ensures entity is converted to model for serialization
  DownloadItemModel _ensureModel(DownloadItemEntity entity) {
    if (entity is DownloadItemModel) {
      return entity;
    }

    return DownloadItemModel(
      id: entity.id,
      shortId: entity.shortId,
      title: entity.title,
      thumbnailUrl: entity.thumbnailUrl,
      videoUrl: entity.videoUrl,
      status: entity.status,
      priority: entity.priority,
      progress: entity.progress,
      downloadedBytes: entity.downloadedBytes,
      totalBytes: entity.totalBytes,
      localPath: entity.localPath,
      errorMessage: entity.errorMessage,
      createdAt: entity.createdAt,
      startedAt: entity.startedAt,
      completedAt: entity.completedAt,
      retryCount: entity.retryCount,
    );
  }

  /// Updates download in storage and broadcasts to stream
  Future<void> _updateDownload(DownloadItemModel download) async {
    try {
      await localDataSource.updateDownload(download);

      if (_downloadStreams.containsKey(download.id)) {
        _downloadStreams[download.id]!.add(download);
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Cleans up resources and cancels active downloads
  void dispose() {
    _stopForegroundService();

    // Cancel all active downloads
    for (final cancelToken in _activeDownloads.values) {
      if (!cancelToken.isCancelled) {
        cancelToken.cancel('Service disposed');
      }
    }

    // Close all streams
    for (final stream in _downloadStreams.values) {
      stream.close();
    }

    _activeDownloads.clear();
    _downloadStreams.clear();
    _queueManager.clear();
    _intentionallyPaused.clear();
  }
}

/// Helper to ignore Future without awaiting
/// Used for fire-and-forget async calls
void unawaited(Future<void> future) {
  // Intentionally not awaited
}
