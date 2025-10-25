import 'package:equatable/equatable.dart';

/// Download status enumeration
/// Tracks lifecycle of download from queued to completion or failure
enum DownloadStatus {
  queued,
  downloading,
  paused,
  completed,
  failed,
  cancelled,
}

/// Download priority enumeration
/// Higher priority downloads are processed first in queue
enum DownloadPriority {
  low,
  normal,
  high,
}

/// Domain entity representing a download item
/// Immutable data class with progress tracking and metadata
class DownloadItemEntity extends Equatable {
  /// Unique identifier for download
  final String id;

  /// Reference to the short being downloaded
  final String shortId;

  /// Display title for notifications and UI
  final String title;

  /// Thumbnail URL for display
  final String thumbnailUrl;

  /// Source video URL
  final String videoUrl;

  /// Current download status
  final DownloadStatus status;

  /// Download priority for queue ordering
  final DownloadPriority priority;

  /// Download progress from 0.0 to 1.0
  final double progress;

  /// Bytes downloaded so far
  final int downloadedBytes;

  /// Total bytes to download
  final int totalBytes;

  /// Local file path when completed
  final String? localPath;

  /// Error message if failed
  final String? errorMessage;

  /// When download was created
  final DateTime createdAt;

  /// When download started
  final DateTime? startedAt;

  /// When download completed
  final DateTime? completedAt;

  /// Number of retry attempts
  final int retryCount;

  const DownloadItemEntity({
    required this.id,
    required this.shortId,
    required this.title,
    required this.thumbnailUrl,
    required this.videoUrl,
    this.status = DownloadStatus.queued,
    this.priority = DownloadPriority.normal,
    this.progress = 0.0,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.localPath,
    this.errorMessage,
    required this.createdAt,
    this.startedAt,
    this.completedAt,
    this.retryCount = 0,
  });

  /// Creates copy with updated fields
  DownloadItemEntity copyWith({
    String? id,
    String? shortId,
    String? title,
    String? thumbnailUrl,
    String? videoUrl,
    DownloadStatus? status,
    DownloadPriority? priority,
    double? progress,
    int? downloadedBytes,
    int? totalBytes,
    String? localPath,
    String? errorMessage,
    DateTime? createdAt,
    DateTime? startedAt,
    DateTime? completedAt,
    int? retryCount,
  }) {
    return DownloadItemEntity(
      id: id ?? this.id,
      shortId: shortId ?? this.shortId,
      title: title ?? this.title,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      videoUrl: videoUrl ?? this.videoUrl,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      progress: progress ?? this.progress,
      downloadedBytes: downloadedBytes ?? this.downloadedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      localPath: localPath ?? this.localPath,
      errorMessage: errorMessage ?? this.errorMessage,
      createdAt: createdAt ?? this.createdAt,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      retryCount: retryCount ?? this.retryCount,
    );
  }

  /// Checks if download is currently active (downloading or queued)
  bool get isActive =>
      status == DownloadStatus.downloading || status == DownloadStatus.queued;

  /// Checks if download can be retried (failed and under retry limit)
  bool get canRetry =>
      status == DownloadStatus.failed && retryCount < 3;

  /// Checks if download can be paused (currently downloading)
  bool get canPause => status == DownloadStatus.downloading;

  /// Checks if download can be resumed (paused or failed)
  bool get canResume =>
      status == DownloadStatus.paused || status == DownloadStatus.failed;

  /// Checks if download can be cancelled (active or paused)
  bool get canCancel => isActive || status == DownloadStatus.paused;

  @override
  List<Object?> get props => [
    id,
    shortId,
    title,
    thumbnailUrl,
    videoUrl,
    status,
    priority,
    progress,
    downloadedBytes,
    totalBytes,
    localPath,
    errorMessage,
    createdAt,
    startedAt,
    completedAt,
    retryCount,
  ];
}