import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// Base class for video player states
abstract class VideoPlayerState extends Equatable {
  const VideoPlayerState();

  @override
  List<Object?> get props => [];
}

/// Initial state before the video player is initialized
class VideoPlayerInitial extends VideoPlayerState {}

/// State during video loading
class VideoPlayerLoading extends VideoPlayerState {}

/// State when the video is ready to play
class VideoPlayerReady extends VideoPlayerState {
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final double volume;
  final bool isMuted;

  const VideoPlayerReady({
    required this.isPlaying,
    required this.position,
    required this.duration,
    required this.volume,
    required this.isMuted,
  });

  @override
  List<Object?> get props => [isPlaying, position, duration, volume, isMuted];

  /// Creates a copy with updated fields
  VideoPlayerReady copyWith({
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    double? volume,
    bool? isMuted,
  }) {
    return VideoPlayerReady(
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      volume: volume ?? this.volume,
      isMuted: isMuted ?? this.isMuted,
    );
  }
}

/// State when an error occurs during video playback
class VideoPlayerError extends VideoPlayerState {
  final String message;

  const VideoPlayerError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Cubit to manage video player state and operations
class VideoPlayerCubit extends Cubit<VideoPlayerState> {
  /// MediaKit Player instance
  Player? _player;

  /// Video controller for UI
  VideoController? _controller;

  /// Stream subscriptions for player events
  StreamSubscription? _positionSubscription;
  StreamSubscription? _playbackSubscription;
  StreamSubscription? _completedSubscription;

  /// Timer for updating position periodically
  Timer? _positionUpdateTimer;

  /// State tracking
  bool _isInitialized = false;
  bool _isDisposing = false;

  VideoPlayerCubit() : super(VideoPlayerInitial());

  /// Access to the player instance
  Player? get player => _player;

  /// Access to the controller instance
  VideoController? get controller => _controller;

  /// Whether the player is initialized
  bool get isInitialized => _isInitialized;

  /// Initialize the video player with a URL
  Future<void> initialize(String videoUrl) async {
    if (_isDisposing) return;

    // Clean up previous player if exists
    if (state is VideoPlayerReady) {
      await dispose();
    }

    emit(VideoPlayerLoading());

    try {
      // Create new player with software rendering configuration for better compatibility
      _player = Player(
        configuration: const PlayerConfiguration(
          vo: 'software', // Use software rendering instead of hardware acceleration
        ),
      );

      _controller = VideoController(_player!);

      // Setup safer position tracking with timer instead of stream
      _positionUpdateTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
        if (_player != null && !_isDisposing) {
          _updateState();
        }
      });

      // Listen to completion events
      _completedSubscription = _player!.stream.completed.listen((completed) {
        if (completed && !_isDisposing) {
          _updateState();
        }
      });

      // Open the media
      await _player!.open(Media(videoUrl));

      _isInitialized = true;

      // Default to paused initially
      await _player!.pause();

      // Emit initial state after a short delay to ensure player is ready
      await Future.delayed(const Duration(milliseconds: 100));
      _updateState();

    } catch (e) {
      _isInitialized = false;
      if (!_isDisposing) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Update the state based on current player state
  void _updateState() {
    if (_player != null && !_isDisposing) {
      try {
        emit(VideoPlayerReady(
          isPlaying: _player!.state.playing,
          position: _player!.state.position,
          duration: _player!.state.duration,
          volume: _player!.state.volume,
          isMuted: _player!.state.volume == 0,
        ));
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Play the video
  Future<void> play() async {
    if (_player != null && !_isDisposing) {
      try {
        await _player!.play();
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Pause the video
  Future<void> pause() async {
    if (_player != null && !_isDisposing) {
      try {
        await _player!.pause();
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Toggle play/pause state
  Future<void> playOrPause() async {
    if (_player != null && !_isDisposing) {
      try {
        if (_player!.state.playing) {
          await _player!.pause();
        } else {
          await _player!.play();
        }
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Seek to a specific position
  Future<void> seekTo(Duration position) async {
    if (_player != null && !_isDisposing) {
      try {
        await _player!.seek(position);
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Set volume level (0.0 - 1.0)
  Future<void> setVolume(double volume) async {
    if (_player != null && !_isDisposing) {
      try {
        await _player!.setVolume(volume);
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Toggle mute state
  Future<void> toggleMute() async {
    if (_player != null && !_isDisposing) {
      try {
        final currentState = state;
        if (currentState is VideoPlayerReady) {
          if (currentState.isMuted) {
            await _player!.setVolume(1.0);
          } else {
            await _player!.setVolume(0.0);
          }
          _updateState();
        }
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  /// Reset video to beginning
  Future<void> reset() async {
    if (_player != null && !_isDisposing) {
      try {
        await _player!.pause();
        await _player!.seek(Duration.zero);
        _updateState();
      } catch (e) {
        emit(VideoPlayerError(message: e.toString()));
      }
    }
  }

  @override
  Future<void> close() async {
    await dispose();
    return super.close();
  }

  /// Dispose of resources
  Future<void> dispose() async {
    if (_isDisposing) return;

    _isDisposing = true;
    _isInitialized = false;

    // Cancel all subscriptions
    await _positionSubscription?.cancel();
    await _playbackSubscription?.cancel();
    await _completedSubscription?.cancel();
    _positionUpdateTimer?.cancel();

    _positionSubscription = null;
    _playbackSubscription = null;
    _completedSubscription = null;
    _positionUpdateTimer = null;

    // Ensure player is paused before disposal
    if (_player != null) {
      try {
        await _player!.pause();
        // Small delay to ensure pause completes
        await Future.delayed(const Duration(milliseconds: 50));
        await _player!.dispose();
      } catch (e) {
        // Ignore errors during disposal
      }
      _player = null;
    }

    _controller = null;

    _isDisposing = false;

    if (!isClosed) {
      emit(VideoPlayerInitial());
    }
  }
}