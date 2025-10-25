import '../../domain/entities/download_item_entity.dart';

/// Data model for download queue items
/// Extends entity with JSON serialization for local persistence
class DownloadItemModel extends DownloadItemEntity {
  const DownloadItemModel({
    required super.id,
    required super.shortId,
    required super.title,
    required super.thumbnailUrl,
    required super.videoUrl,
    super.status,
    super.priority,
    super.progress,
    super.downloadedBytes,
    super.totalBytes,
    super.localPath,
    super.errorMessage,
    required super.createdAt,
    super.startedAt,
    super.completedAt,
    super.retryCount,
  });

  /// Creates model from JSON map stored in local database
  factory DownloadItemModel.fromJson(Map<String, dynamic> json) {
    return DownloadItemModel(
      id: json['id'] ?? '',
      shortId: json['short_id'] ?? '',
      title: json['title'] ?? '',
      thumbnailUrl: json['thumbnail_url'] ?? '',
      videoUrl: json['video_url'] ?? '',
      status: DownloadStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => DownloadStatus.queued,
      ),
      priority: DownloadPriority.values.firstWhere(
        (e) => e.name == json['priority'],
        orElse: () => DownloadPriority.normal,
      ),
      progress: (json['progress'] ?? 0.0).toDouble(),
      downloadedBytes: json['downloaded_bytes'] ?? 0,
      totalBytes: json['total_bytes'] ?? 0,
      localPath: json['local_path'],
      errorMessage: json['error_message'],
      createdAt: DateTime.parse(json['created_at']),
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      retryCount: json['retry_count'] ?? 0,
    );
  }

  /// Converts model to JSON map for persistence
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'short_id': shortId,
      'title': title,
      'thumbnail_url': thumbnailUrl,
      'video_url': videoUrl,
      'status': status.name,
      'priority': priority.name,
      'progress': progress,
      'downloaded_bytes': downloadedBytes,
      'total_bytes': totalBytes,
      'local_path': localPath,
      'error_message': errorMessage,
      'created_at': createdAt.toIso8601String(),
      'started_at': startedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'retry_count': retryCount,
    };
  }
}
