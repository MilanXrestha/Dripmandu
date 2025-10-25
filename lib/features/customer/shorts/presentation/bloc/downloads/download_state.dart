import 'package:equatable/equatable.dart';
import '../../../domain/entities/download_item_entity.dart';

/// Download manager status enumeration
enum DownloadManagerStatus {
  initial,
  loading,
  loaded,
  error,
}

/// Immutable state for download manager
/// Contains all downloads with filtered getters for different states
class DownloadState extends Equatable {
  final DownloadManagerStatus status;
  final List<DownloadItemEntity> downloads;
  final String? errorMessage;
  final int totalDownloadedSize;

  const DownloadState({
    this.status = DownloadManagerStatus.initial,
    this.downloads = const [],
    this.errorMessage,
    this.totalDownloadedSize = 0,
  });

  /// Returns active downloads (downloading, queued, or paused)
  /// Paused downloads are included to show in active tab
  List<DownloadItemEntity> get activeDownloads => downloads
      .where((d) =>
  d.status == DownloadStatus.downloading ||
      d.status == DownloadStatus.queued ||
      d.status == DownloadStatus.paused)
      .toList();

  /// Returns only completed downloads
  List<DownloadItemEntity> get completedDownloads => downloads
      .where((d) => d.status == DownloadStatus.completed)
      .toList();

  /// Returns failed and cancelled downloads
  List<DownloadItemEntity> get failedDownloads => downloads
      .where((d) =>
  d.status == DownloadStatus.failed ||
      d.status == DownloadStatus.cancelled)
      .toList();

  /// Creates copy with updated fields
  DownloadState copyWith({
    DownloadManagerStatus? status,
    List<DownloadItemEntity>? downloads,
    String? errorMessage,
    int? totalDownloadedSize,
  }) {
    return DownloadState(
      status: status ?? this.status,
      downloads: downloads ?? this.downloads,
      errorMessage: errorMessage,
      totalDownloadedSize: totalDownloadedSize ?? this.totalDownloadedSize,
    );
  }

  @override
  List<Object?> get props => [
    status,
    downloads,
    errorMessage,
    totalDownloadedSize,
  ];
}