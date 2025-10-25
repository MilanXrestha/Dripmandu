import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_video_caching/flutter_video_caching.dart';
import '../../../../../../core/storage/local/hive_manager.dart';
import '../../../domain/entities/short_entity.dart';
import '../../../domain/usecases/download_short_usecase.dart';
import '../../../domain/usecases/get_shorts_usecase.dart';
import '../../../domain/usecases/like_short_usecase.dart';
import 'shorts_event.dart';
import 'shorts_state.dart';

/// BLoC for managing shorts feed
/// Handles loading, pagination, likes, views, downloads, and video pre-caching
class ShortsBloc extends Bloc<ShortsEvent, ShortsState> {
  final GetShortsUseCase getShortsUseCase;
  final LikeShortUseCase likeShortUseCase;
  final DownloadShortUseCase downloadShortUseCase;

  /// Number of shorts to fetch per page
  static const int _pageSize = 50;

  /// Hive storage key for persisting like states
  static const String _likesBoxKey = 'shorts_likes';

  ShortsBloc({
    required this.getShortsUseCase,
    required this.likeShortUseCase,
    required this.downloadShortUseCase,
  }) : super(const ShortsState()) {
    on<ShortsLoadEvent>(_onLoad);
    on<ShortsLoadMoreEvent>(_onLoadMore);
    on<ShortsLikeToggleEvent>(_onLikeToggle);
    on<ShortsViewIncrementEvent>(_onViewIncrement);
    on<ShortsDownloadEvent>(_onDownload);
    on<ShortsPageChangedEvent>(_onPageChanged);
  }

  /// Loads initial page of shorts
  /// Applies saved like states and pre-caches first 3 videos
  Future<void> _onLoad(ShortsLoadEvent event, Emitter<ShortsState> emit) async {
    try {
      emit(state.copyWith(status: ShortsStatus.loading));

      final shorts = await getShortsUseCase(limit: _pageSize, offset: 0);
      final shortsWithLikes = await _applySavedLikes(shorts);

      emit(state.copyWith(
        status: ShortsStatus.loaded,
        shorts: shortsWithLikes,
        hasReachedMax: shorts.length < _pageSize,
        currentPage: 0,
      ));

      // Pre-cache initial videos for smooth playback
      if (shortsWithLikes.isNotEmpty) {
        _precacheInitialVideos(shortsWithLikes);
      }
    } catch (e) {
      emit(state.copyWith(
        status: ShortsStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  /// Loads next page of shorts
  /// Triggered when user scrolls near end of current list
  Future<void> _onLoadMore(ShortsLoadMoreEvent event, Emitter<ShortsState> emit) async {
    if (state.hasReachedMax) return;

    try {
      final nextPage = state.currentPage + 1;
      final offset = nextPage * _pageSize;

      final newShorts = await getShortsUseCase(limit: _pageSize, offset: offset);
      final newShortsWithLikes = await _applySavedLikes(newShorts);

      final allShorts = List<CustomerShortEntity>.from(state.shorts)
        ..addAll(newShortsWithLikes);

      emit(state.copyWith(
        status: ShortsStatus.loaded,
        shorts: allShorts,
        hasReachedMax: newShorts.length < _pageSize,
        currentPage: nextPage,
      ));
    } catch (e) {
      // Silently handle pagination errors to not disrupt viewing
    }
  }

  /// Toggles like state for a short
  /// Updates UI immediately and syncs with backend asynchronously
  Future<void> _onLikeToggle(ShortsLikeToggleEvent event, Emitter<ShortsState> emit) async {
    try {
      final updatedShorts = state.shorts.map((short) {
        if (short.id == event.shortId) {
          final newIsLiked = !short.isLiked;
          _saveLikeState(event.shortId, newIsLiked);
          return short.copyWith(
            isLiked: newIsLiked,
            likeCount: newIsLiked ? short.likeCount + 1 : short.likeCount - 1,
          );
        }
        return short;
      }).toList();

      emit(state.copyWith(shorts: updatedShorts));

      // Sync with backend without blocking UI
      try {
        await likeShortUseCase(event.shortId);
      } catch (e) {
        // Silently handle backend sync failures
      }
    } catch (e) {
      // Silently handle like toggle errors
    }
  }

  /// Increments view count for analytics
  /// Fire-and-forget operation
  Future<void> _onViewIncrement(ShortsViewIncrementEvent event, Emitter<ShortsState> emit) async {
    getShortsUseCase.repository.incrementViewCount(event.shortId);
  }

  /// Downloads a short video for offline viewing
  Future<void> _onDownload(ShortsDownloadEvent event, Emitter<ShortsState> emit) async {
    try {
      final short = state.shorts.firstWhere((s) => s.id == event.shortId);
      await downloadShortUseCase(short.id, short.videoUrl, short.title);
    } catch (e) {
      // Silently handle download errors
    }
  }

  /// Handles page change in shorts viewer
  /// Triggers pre-caching of upcoming videos
  Future<void> _onPageChanged(ShortsPageChangedEvent event, Emitter<ShortsState> emit) async {
    _precacheNextVideos(state.shorts, event.index);
  }

  /// Pre-caches first 3 videos on initial load
  /// Improves playback experience for first few shorts
  void _precacheInitialVideos(List<CustomerShortEntity> shorts) {
    for (int i = 0; i < 3 && i < shorts.length; i++) {
      if (!shorts[i].isDownloaded) {
        _precacheVideo(shorts[i].videoUrl);
      }
    }
  }

  /// Pre-caches next 2 videos after current index
  /// Background caching for smooth scrolling experience
  void _precacheNextVideos(List<CustomerShortEntity> shorts, int currentIndex) {
    for (int i = currentIndex + 1; i <= currentIndex + 2 && i < shorts.length; i++) {
      if (!shorts[i].isDownloaded) {
        _precacheVideo(shorts[i].videoUrl);
      }
    }
  }

  /// Queues video for background caching
  /// Uses flutter_video_caching for efficient pre-loading
  void _precacheVideo(String url) {
    String videoUrl = url;

    // Ensure HTTPS for caching library
    if (videoUrl.startsWith('http://')) {
      videoUrl = videoUrl.replaceFirst('http://', 'https://');
    }

    VideoCaching.precache(
      videoUrl,
      cacheSegments: 3,
      downloadNow: false,
      progressListen: false,
    ).then((_) {
      // Video queued for pre-caching
    }).catchError((e) {
      // Silently handle pre-cache errors
    });
  }

  /// Persists like state to local storage
  Future<void> _saveLikeState(String shortId, bool isLiked) async {
    try {
      final likes = HiveManager.getSetting<Map>(_likesBoxKey) ?? {};
      likes[shortId] = isLiked;
      await HiveManager.saveSetting(_likesBoxKey, likes);
    } catch (e) {
      // Silently handle storage errors
    }
  }

  /// Applies saved like states to shorts
  /// Ensures consistency between sessions
  Future<List<CustomerShortEntity>> _applySavedLikes(List<CustomerShortEntity> shorts) async {
    try {
      final likes = HiveManager.getSetting<Map>(_likesBoxKey) ?? {};
      return shorts.map((short) {
        final savedIsLiked = likes[short.id];
        if (savedIsLiked != null && savedIsLiked is bool) {
          return short.copyWith(isLiked: savedIsLiked);
        }
        return short;
      }).toList();
    } catch (e) {
      return shorts;
    }
  }
}