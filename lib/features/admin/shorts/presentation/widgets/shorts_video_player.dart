import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:visibility_detector/visibility_detector.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../cubit/video_player_cubit.dart';

class ShortsVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String thumbnailUrl;
  final bool autoPlay;
  final bool showControls;
  final bool muted;
  final double aspectRatio;
  final VoidCallback? onVideoEnded;
  final BorderRadius? borderRadius;
  final VoidCallback? onClose;

  const ShortsVideoPlayer({
    Key? key,
    required this.videoUrl,
    this.thumbnailUrl = '',
    this.autoPlay = false,
    this.showControls = true,
    this.muted = false,
    this.aspectRatio = 9 / 16, // Default to vertical video
    this.onVideoEnded,
    this.borderRadius,
    this.onClose,
  }) : super(key: key);

  @override
  State<ShortsVideoPlayer> createState() => _ShortsVideoPlayerState();
}

class _ShortsVideoPlayerState extends State<ShortsVideoPlayer> {
  bool _isVideoInitialized = false;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isError = false;
  String _errorMessage = '';

  // For visibility detection
  bool _isVisible = false;
  final String _visibilityKey = UniqueKey().toString();
  final GlobalKey _videoKey = GlobalKey();

  late VideoPlayerCubit _videoPlayerCubit;
  bool _ownsCubit = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  void _initializePlayer() {
    // Always create our own instance for safety
    _videoPlayerCubit = VideoPlayerCubit();
    _ownsCubit = true;

    if (widget.videoUrl.isNotEmpty) {
      _videoPlayerCubit.initialize(widget.videoUrl);
    } else {
      setState(() {
        _isError = true;
        _errorMessage = 'Video URL is empty';
      });
    }
  }

  void _togglePlayPause() {
    if (!_isVideoInitialized || _isError) return;
    _videoPlayerCubit.playOrPause();
  }

  void _toggleControls() {
    if (!mounted) return;

    setState(() {
      _showControls = !_showControls;
    });

    // Auto-hide controls after a delay if video is playing
    if (_showControls && _isPlaying) {
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted && _isPlaying) {
          setState(() {
            _showControls = false;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;

    // Only dispose the cubit if we created it
    if (_ownsCubit) {
      _videoPlayerCubit.dispose().then((_) {
        _videoPlayerCubit.close();
      });
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = widget.borderRadius ?? BorderRadius.circular(12.r);

    return BlocProvider.value(
      value: _videoPlayerCubit,
      child: BlocConsumer<VideoPlayerCubit, VideoPlayerState>(
        listener: (context, state) {
          if (_isDisposed) return;

          if (state is VideoPlayerReady) {
            setState(() {
              _isVideoInitialized = true;
              _isPlaying = state.isPlaying;
              _isError = false;

              // Auto-play if enabled and visible
              if (widget.autoPlay && _isVisible && !_isPlaying) {
                _videoPlayerCubit.play();
              }

              // Apply mute setting
              if (widget.muted && state.volume > 0) {
                _videoPlayerCubit.setVolume(0);
              }
            });

            // Hide controls after a delay if playing
            if (_isPlaying && _showControls) {
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted && _isPlaying) {
                  setState(() {
                    _showControls = false;
                  });
                }
              });
            }
          } else if (state is VideoPlayerError) {
            if (mounted) {
              setState(() {
                _isError = true;
                _errorMessage = state.message;
              });
            }
          } else if (state is VideoPlayerLoading) {
            if (mounted) {
              setState(() {
                _isVideoInitialized = false;
                _isError = false;
              });
            }
          }
        },
        builder: (context, state) {
          return VisibilityDetector(
            key: Key(_visibilityKey),
            onVisibilityChanged: (info) {
              final isVisible = info.visibleFraction > 0.7;
              if (_isVisible != isVisible) {
                _isVisible = isVisible;

                // Auto-play/pause based on visibility
                if (_isVideoInitialized && !_isError) {
                  if (isVisible && widget.autoPlay) {
                    _videoPlayerCubit.play();
                  } else if (!isVisible && state is VideoPlayerReady && state.isPlaying) {
                    _videoPlayerCubit.pause();
                  }
                }
              }
            },
            child: Container(
              key: _videoKey,
              decoration: BoxDecoration(
                color: colors.textPrimary.withOpacity(0.05),
                borderRadius: borderRadius,
                border: Border.all(
                  color: colors.primary.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: borderRadius,
                child: Stack(
                  children: [
                    // Video or thumbnail
                    _buildVideoContent(state, isDarkMode, borderRadius),

                    // Controls overlay
                    if (widget.showControls && _showControls && _isVideoInitialized && !_isError)
                      _buildControlsOverlay(colors, state),

                    // Error display
                    if (_isError)
                      _buildErrorDisplay(colors),

                    // Video progress indicator
                    if (_isVideoInitialized && !_isError && state is VideoPlayerReady)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: _buildProgressBar(colors, state),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVideoContent(VideoPlayerState state, bool isDarkMode, BorderRadius borderRadius) {
    if (_isVideoInitialized && !_isError && state is VideoPlayerReady && _videoPlayerCubit.controller != null) {
      // Show the video player
      return GestureDetector(
        onTap: _toggleControls,
        child: SizedBox(
          width: double.infinity, // Ensure full width
          height: double.infinity, // Ensure full height
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Video(
              controller: _videoPlayerCubit.controller!,
              controls: NoVideoControls,
              fit: BoxFit.contain,
            ),
          ),
        ),
      );
    } else if (state is VideoPlayerLoading && !_isError) {
      // Show thumbnail or loading indicator
      return _buildLoadingOrThumbnail(isDarkMode, borderRadius);
    } else {
      // Show error placeholder
      return Container(
        color: Colors.black,
        child: Center(
          child: Icon(
            Icons.error_outline,
            color: Colors.white,
            size: 50.sp,
          ),
        ),
      );
    }
  }

  Widget _buildLoadingOrThumbnail(bool isDarkMode, BorderRadius borderRadius) {
    if (widget.thumbnailUrl.isNotEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          // Thumbnail
          CachedNetworkImage(
            imageUrl: widget.thumbnailUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.black,
              child: Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.colors.primary,
                  ),
                ),
              ),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.black,
              child: Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: Colors.white,
                  size: 40.sp,
                ),
              ),
            ),
          ),

          // Loading overlay
          Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                context.colors.primary,
              ),
            ),
          ),
        ],
      );
    } else {
      // No thumbnail, just show loading
      return Container(
        color: Colors.black.withOpacity(0.7),
        child: Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(
              context.colors.primary,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildControlsOverlay(AppColors colors, VideoPlayerState state) {
    final isMuted = state is VideoPlayerReady ? state.isMuted : widget.muted;

    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black.withOpacity(0.4),
              Colors.black.withOpacity(0.2),
              Colors.black.withOpacity(0.4),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Play/pause button
            Center(
              child: IconButton(
                onPressed: _togglePlayPause,
                icon: Icon(
                  _isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                  color: Colors.white,
                  size: 60.sp,
                ),
                padding: EdgeInsets.zero,
              ),
            ),

            // Mute button
            Positioned(
              top: 10.h,
              right: 10.w,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: Icon(
                    isMuted ? Icons.volume_off : Icons.volume_up,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                  onPressed: () {
                    _videoPlayerCubit.toggleMute();
                  },
                ),
              ),
            ),

            // Close button
            if (widget.onClose != null)
              Positioned(
                top: 10.h,
                left: 10.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                    onPressed: widget.onClose,
                  ),
                ),
              ),

            // Timestamp
            if (state is VideoPlayerReady)
              Positioned(
                bottom: 20.h,
                left: 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  child: Text(
                    '${_formatDuration(state.position)} / ${_formatDuration(state.duration)}',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(AppColors colors, VideoPlayerReady state) {
    return SliderTheme(
      data: SliderThemeData(
        trackHeight: 2.h,
        thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6.r),
        overlayShape: RoundSliderOverlayShape(overlayRadius: 12.r),
        thumbColor: colors.primary,
        activeTrackColor: colors.primary,
        inactiveTrackColor: Colors.grey.withOpacity(0.5),
        overlayColor: colors.primary.withOpacity(0.2),
      ),
      child: Slider(
        value: state.position.inMilliseconds.toDouble(),
        min: 0,
        max: state.duration.inMilliseconds > 0
            ? state.duration.inMilliseconds.toDouble()
            : 1.0, // Prevent division by zero
        onChanged: (value) {
          _videoPlayerCubit.seekTo(Duration(milliseconds: value.toInt()));
        },
      ),
    );
  }

  Widget _buildErrorDisplay(AppColors colors) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.white,
              size: 50.sp,
            ),
            SizedBox(height: 16.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                _errorMessage,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: () {
                _videoPlayerCubit.initialize(widget.videoUrl);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                'Retry',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}