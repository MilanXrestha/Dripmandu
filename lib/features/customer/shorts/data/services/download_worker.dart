import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:workmanager/workmanager.dart';
import '../../../../../firebase_options.dart';
import '../../domain/entities/download_item_entity.dart';
import 'download_service.dart';
import '../../../../../core/di/injection_container.dart' as di;

/// Background task entry point for WorkManager
/// Handles download resumption when app is closed or killed
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      // Initialize Firebase for background context
      try {
        await Firebase.initializeApp(
          options: DefaultFirebaseOptions.currentPlatform,
        );
      } catch (e) {
        if (!e.toString().contains('duplicate-app')) {
          rethrow;
        }
      }

      // Initialize dependency injection
      await di.init();

      final downloadService = di.sl<DownloadService>();

      // Resume any interrupted downloads (excluding paused ones)
      await _resumePendingDownloads(downloadService);

      return Future.value(true);
    } catch (e, stackTrace) {
      return Future.value(false);
    }
  });
}

/// Resumes only queued downloads, preserving user-paused downloads
/// Paused downloads remain paused until user manually resumes
Future<void> _resumePendingDownloads(DownloadService downloadService) async {
  try {
    final downloads = await downloadService.localDataSource.getAllDownloads();

    for (final download in downloads) {
      // Only resume downloads that were in queued state
      // Do not resume paused downloads automatically
      if (download.status == DownloadStatus.queued) {
        await downloadService.resumeDownload(download.id);
      }
    }
  } catch (e) {
    // Silently handle resume errors in background
  }
}

/// Manages background work scheduling for download operations
class DownloadWorkerManager {
  /// Unique identifier for the background task
  static const String _uniqueTaskName =
      'com.ecommerce.quickcart.download_worker';

  /// Initializes WorkManager with callback dispatcher
  static Future<void> initialize() async {
    try {
      await Workmanager().initialize(callbackDispatcher, isInDebugMode: true);
    } catch (e) {
      rethrow;
    }
  }

  /// Registers periodic background sync task
  /// Runs every 15 minutes to check for pending downloads
  static Future<void> registerPeriodicSync() async {
    try {
      await Workmanager().registerPeriodicTask(
        _uniqueTaskName,
        'downloadSync',
        frequency: const Duration(minutes: 15),
        constraints: Constraints(
          networkType: NetworkType.connected,
          requiresBatteryNotLow: true,
        ),
        existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(seconds: 10),
      );
    } catch (e) {
      // Silently handle registration errors
    }
  }

  /// Registers one-time immediate task for urgent download processing
  static Future<void> registerImmediateTask() async {
    try {
      await Workmanager().registerOneOffTask(
        '${_uniqueTaskName}_immediate_${DateTime.now().millisecondsSinceEpoch}',
        'downloadSync',
        constraints: Constraints(networkType: NetworkType.connected),
        initialDelay: const Duration(seconds: 1),
        existingWorkPolicy: ExistingWorkPolicy.replace,
        backoffPolicy: BackoffPolicy.exponential,
        backoffPolicyDelay: const Duration(seconds: 5),
      );
    } catch (e) {
      // Silently handle registration errors
    }
  }

  /// Cancels all scheduled background tasks
  static Future<void> cancelAll() async {
    try {
      await Workmanager().cancelAll();
    } catch (e) {
      // Silently handle cancellation errors
    }
  }

  /// Cancels specific background task by name
  static Future<void> cancelTask(String uniqueName) async {
    try {
      await Workmanager().cancelByUniqueName(uniqueName);
    } catch (e) {
      // Silently handle cancellation errors
    }
  }
}
