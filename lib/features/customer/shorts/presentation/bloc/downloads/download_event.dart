import 'package:equatable/equatable.dart';
import '../../../domain/entities/download_item_entity.dart';

/// Base class for all download-related events
abstract class DownloadEvent extends Equatable {
  const DownloadEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all downloads from repository
class DownloadLoadEvent extends DownloadEvent {
  const DownloadLoadEvent();
}

/// Event to start a new download
class DownloadStartEvent extends DownloadEvent {
  final String shortId;
  final String videoUrl;
  final String title;

  const DownloadStartEvent({
    required this.shortId,
    required this.videoUrl,
    required this.title,
  });

  @override
  List<Object?> get props => [shortId, videoUrl, title];
}

/// Event to pause an active download
class DownloadPauseEvent extends DownloadEvent {
  final String downloadId;

  const DownloadPauseEvent(this.downloadId);

  @override
  List<Object?> get props => [downloadId];
}

/// Event to resume a paused download
class DownloadResumeEvent extends DownloadEvent {
  final String downloadId;

  const DownloadResumeEvent(this.downloadId);

  @override
  List<Object?> get props => [downloadId];
}

/// Event to cancel an active or paused download
class DownloadCancelEvent extends DownloadEvent {
  final String downloadId;

  const DownloadCancelEvent(this.downloadId);

  @override
  List<Object?> get props => [downloadId];
}

/// Event to delete a completed download
class DownloadDeleteEvent extends DownloadEvent {
  final String downloadId;

  const DownloadDeleteEvent(this.downloadId);

  @override
  List<Object?> get props => [downloadId];
}

/// Event to retry a failed download
class DownloadRetryEvent extends DownloadEvent {
  final String downloadId;

  const DownloadRetryEvent(this.downloadId);

  @override
  List<Object?> get props => [downloadId];
}

/// Event for real-time download progress updates
class DownloadUpdateEvent extends DownloadEvent {
  final DownloadItemEntity download;

  const DownloadUpdateEvent(this.download);

  @override
  List<Object?> get props => [download];
}