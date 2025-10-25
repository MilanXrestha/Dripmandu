import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/download_item_entity.dart';
import '../../../domain/repositories/download_repository.dart';
import 'download_event.dart';
import 'download_state.dart';

/// BLoC for managing download operations
/// Handles download lifecycle: start, pause, resume, cancel, delete, retry
/// Provides real-time updates through streams
class DownloadBloc extends Bloc<DownloadEvent, DownloadState> {
  final DownloadRepository repository;

  /// Active subscriptions to individual download progress streams
  final Map<String, StreamSubscription> _downloadSubscriptions = {};

  /// Stream controller for emitting snackbar messages to UI
  final _snackbarController = StreamController<String>.broadcast();
  Stream<String> get snackbarStream => _snackbarController.stream;

  DownloadBloc({required this.repository}) : super(const DownloadState()) {
    on<DownloadLoadEvent>(_onLoad);
    on<DownloadStartEvent>(_onStart);
    on<DownloadPauseEvent>(_onPause);
    on<DownloadResumeEvent>(_onResume);
    on<DownloadCancelEvent>(_onCancel);
    on<DownloadDeleteEvent>(_onDelete);
    on<DownloadRetryEvent>(_onRetry);
    on<DownloadUpdateEvent>(_onUpdate);
  }

  /// Loads all downloads from repository
  /// Subscribes to active downloads for real-time progress updates
  Future<void> _onLoad(
      DownloadLoadEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      emit(state.copyWith(status: DownloadManagerStatus.loading));

      final downloads = await repository.getAllDownloads();
      final totalSize = await repository.getDownloadedSize();

      emit(state.copyWith(
        status: DownloadManagerStatus.loaded,
        downloads: downloads,
        totalDownloadedSize: totalSize,
      ));

      // Subscribe to active downloads for progress updates
      for (final download in downloads) {
        if (download.isActive) {
          _subscribeToDownload(download.id);
        }
      }
    } catch (e) {
      emit(state.copyWith(
        status: DownloadManagerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Starts a new download
  /// Subscribes to download progress and reloads state
  Future<void> _onStart(
      DownloadStartEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      final downloadId = await repository.downloadShort(
        event.shortId,
        event.videoUrl,
        event.title,
      );

      _subscribeToDownload(downloadId);

      add(const DownloadLoadEvent());
    } catch (e) {
      _emitSnackbar('❌ Failed to start download');

      emit(state.copyWith(
        status: DownloadManagerStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Pauses an active download
  Future<void> _onPause(
      DownloadPauseEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      await repository.pauseDownload(event.downloadId);
      add(const DownloadLoadEvent());
    } catch (e) {
      // Silently handle pause errors
    }
  }

  /// Resumes a paused download
  /// Re-subscribes to download progress
  Future<void> _onResume(
      DownloadResumeEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      await repository.resumeDownload(event.downloadId);
      _subscribeToDownload(event.downloadId);
      add(const DownloadLoadEvent());
    } catch (e) {
      // Silently handle resume errors
    }
  }

  /// Cancels an active download
  /// Unsubscribes from progress updates
  Future<void> _onCancel(
      DownloadCancelEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      await repository.cancelDownload(event.downloadId);
      _unsubscribeFromDownload(event.downloadId);
      add(const DownloadLoadEvent());
    } catch (e) {
      // Silently handle cancel errors
    }
  }

  /// Deletes a completed download
  /// Removes file and unsubscribes from updates
  Future<void> _onDelete(
      DownloadDeleteEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      await repository.deleteDownload(event.downloadId);
      _unsubscribeFromDownload(event.downloadId);
      add(const DownloadLoadEvent());
    } catch (e) {
      // Silently handle delete errors
    }
  }

  /// Retries a failed download
  /// Re-subscribes to download progress
  Future<void> _onRetry(
      DownloadRetryEvent event,
      Emitter<DownloadState> emit,
      ) async {
    try {
      await repository.retryDownload(event.downloadId);
      _subscribeToDownload(event.downloadId);
      add(const DownloadLoadEvent());
    } catch (e) {
      // Silently handle retry errors
    }
  }

  /// Handles real-time download progress updates
  /// Updates specific download in state without full reload
  void _onUpdate(
      DownloadUpdateEvent event,
      Emitter<DownloadState> emit,
      ) {
    final updatedDownloads = state.downloads.map((d) {
      if (d.id == event.download.id) {
        return event.download;
      }
      return d;
    }).toList();

    emit(state.copyWith(downloads: updatedDownloads));
  }

  /// Emits snackbar message to UI through stream
  void _emitSnackbar(String message) {
    if (!_snackbarController.isClosed) {
      _snackbarController.add(message);
    }
  }

  /// Subscribes to individual download progress stream
  /// Cancels existing subscription if present
  void _subscribeToDownload(String downloadId) {
    _downloadSubscriptions[downloadId]?.cancel();

    _downloadSubscriptions[downloadId] = repository
        .watchDownload(downloadId)
        .listen((download) {
      add(DownloadUpdateEvent(download));
    });
  }

  /// Unsubscribes from download progress stream
  void _unsubscribeFromDownload(String downloadId) {
    _downloadSubscriptions[downloadId]?.cancel();
    _downloadSubscriptions.remove(downloadId);
  }

  @override
  Future<void> close() {
    // Cancel all active subscriptions
    for (final subscription in _downloadSubscriptions.values) {
      subscription.cancel();
    }
    _downloadSubscriptions.clear();
    _snackbarController.close();
    return super.close();
  }
}