import '../entities/download_item_entity.dart';

/// Repository contract for download operations
/// Defines interface for download management
abstract class DownloadRepository {
  /// Initiates download for a short video
  /// Returns unique download ID for tracking
  Future<String> downloadShort(String shortId, String videoUrl, String title);

  /// Pauses an active download
  Future<void> pauseDownload(String downloadId);

  /// Resumes a paused download
  Future<void> resumeDownload(String downloadId);

  /// Cancels a download and removes files
  Future<void> cancelDownload(String downloadId);

  /// Deletes a completed download
  Future<void> deleteDownload(String downloadId);

  /// Retrieves all downloads regardless of status
  Future<List<DownloadItemEntity>> getAllDownloads();

  /// Finds specific download by ID
  Future<DownloadItemEntity?> getDownloadById(String id);

  /// Creates stream for real-time download progress
  Stream<DownloadItemEntity> watchDownload(String downloadId);

  /// Retries a failed download
  Future<void> retryDownload(String downloadId);

  /// Calculates total size of all downloaded content
  Future<int> getDownloadedSize();
}