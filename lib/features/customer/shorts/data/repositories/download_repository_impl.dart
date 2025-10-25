import 'dart:async';
import 'dart:io';
import '../../domain/entities/download_item_entity.dart';
import '../../domain/repositories/download_repository.dart';
import '../datasources/local/download_local_datasource.dart';
import '../datasources/local/shorts_local_datasource.dart';
import '../services/download_service.dart';

/// Implementation of download repository
/// Orchestrates download operations and file management
class DownloadRepositoryImpl implements DownloadRepository {
  final DownloadLocalDataSource localDataSource;
  final ShortsLocalDataSource shortsLocalDataSource;
  final DownloadService downloadService;

  DownloadRepositoryImpl({
    required this.localDataSource,
    required this.shortsLocalDataSource,
    required this.downloadService,
  });

  @override
  Future<String> downloadShort(
      String shortId,
      String videoUrl,
      String title,
      ) async {
    try {
      return await downloadService.enqueueDownload(
        shortId: shortId,
        videoUrl: videoUrl,
        title: title,
      );
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> pauseDownload(String downloadId) async {
    await downloadService.pauseDownload(downloadId);
  }

  @override
  Future<void> resumeDownload(String downloadId) async {
    await downloadService.resumeDownload(downloadId);
  }

  @override
  Future<void> cancelDownload(String downloadId) async {
    await downloadService.cancelDownload(downloadId);
  }

  @override
  Future<void> deleteDownload(String downloadId) async {
    try {
      final download = await localDataSource.getDownloadById(downloadId);

      if (download != null && download.localPath != null) {
        // Remove physical file from storage
        final file = File(download.localPath!);
        if (await file.exists()) {
          await file.delete();
        }

        // Update shorts cache to reflect removal
        await shortsLocalDataSource.markAsDownloaded(
          download.shortId,
          '', // Clear local path
        );
      }

      await localDataSource.deleteDownload(downloadId);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<DownloadItemEntity>> getAllDownloads() async {
    return await localDataSource.getAllDownloads();
  }

  @override
  Future<DownloadItemEntity?> getDownloadById(String id) async {
    return await localDataSource.getDownloadById(id);
  }

  @override
  Stream<DownloadItemEntity> watchDownload(String downloadId) {
    return downloadService.watchDownload(downloadId);
  }

  @override
  Future<void> retryDownload(String downloadId) async {
    await downloadService.retryDownload(downloadId);
  }

  @override
  Future<int> getDownloadedSize() async {
    try {
      final downloads = await getAllDownloads();
      int totalSize = 0;

      for (final download in downloads) {
        if (download.status == DownloadStatus.completed &&
            download.localPath != null) {
          final file = File(download.localPath!);
          if (await file.exists()) {
            totalSize += await file.length();
          }
        }
      }

      return totalSize;
    } catch (e) {
      return 0;
    }
  }
}