import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_video_caching/flutter_video_caching.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../domain/entities/short_entity.dart';
import 'shorts_action_buttons.dart';
import 'shorts_info_overlay.dart';

/// Individual video player for shorts feed
/// Manages video playback, caching, and user interactions
/// Displays product card if short is linked to a product
class ShortsVideoPlayer extends StatefulWidget {
  final CustomerShortEntity short;
  final bool isCurrentPage;
  final bool shouldPlay;

  const ShortsVideoPlayer({
    Key? key,
    required this.short,
    required this.isCurrentPage,
    required this.shouldPlay,
  }) : super(key: key);

  @override
  State<ShortsVideoPlayer> createState() => _ShortsVideoPlayerState();
}

class _ShortsVideoPlayerState extends State<ShortsVideoPlayer> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _showPlayPauseIcon = false;
  Timer? _hideIconTimer;
  bool _hasStartedPlaying = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  @override
  void didUpdateWidget(ShortsVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Handle playback state changes when widget updates
    if (widget.shouldPlay != oldWidget.shouldPlay ||
        widget.isCurrentPage != oldWidget.isCurrentPage) {
      _handlePlayback();
    }
  }

  /// Controls video playback based on page state and app visibility
  void _handlePlayback() {
    if (!_isInitialized || _controller == null) return;

    if (widget.isCurrentPage && widget.shouldPlay) {
      _controller?.play();
      _hasStartedPlaying = true;
    } else {
      _controller?.pause();
    }
  }

  @override
  void dispose() {
    _hideIconTimer?.cancel();
    _controller?.pause();
    _controller?.dispose();
    super.dispose();
  }

  /// Initializes video from downloaded file or cached URL
  Future<void> _initializeVideo() async {
    try {
      VideoPlayerController controller;

      // Check if video is downloaded locally
      if (widget.short.isDownloaded && widget.short.localVideoPath != null) {
        final file = File(widget.short.localVideoPath!);
        if (await file.exists()) {
          controller = VideoPlayerController.file(file);
        } else {
          controller = _createCachedController();
        }
      } else {
        controller = _createCachedController();
      }

      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) {
        controller.dispose();
        return;
      }

      setState(() {
        _controller = controller;
        _isInitialized = true;
      });

      _handlePlayback();
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Failed to load video';
        });
      }
    }
  }

  /// Creates video controller with caching support
  /// Ensures HTTPS protocol for caching library compatibility
  VideoPlayerController _createCachedController() {
    String videoUrl = widget.short.videoUrl;

    // Convert HTTP to HTTPS for caching
    if (videoUrl.startsWith('http://')) {
      videoUrl = videoUrl.replaceFirst('http://', 'https://');
    }

    final cachedUri = videoUrl.toLocalUri();

    return VideoPlayerController.networkUrl(
      cachedUri,
      videoPlayerOptions: VideoPlayerOptions(
        mixWithOthers: false,
        allowBackgroundPlayback: false,
      ),
      httpHeaders: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      },
    )..setVolume(1.0);
  }

  /// Toggles play/pause state and shows visual feedback
  void _togglePlayPause() {
    if (_controller == null || !_isInitialized) return;

    setState(() {
      if (_controller!.value.isPlaying) {
        _controller!.pause();
      } else {
        _controller!.play();
      }
      _showPlayPauseIcon = true;
    });

    // Hide icon after brief delay
    _hideIconTimer?.cancel();
    _hideIconTimer = Timer(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() => _showPlayPauseIcon = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GestureDetector(
      onTap: _togglePlayPause,
      child: Container(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Video player
            if (_isInitialized && _controller != null)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller!.value.aspectRatio,
                  child: VideoPlayer(_controller!),
                ),
              )
            else if (_hasError)
              _buildError(colors)
            else
              Container(color: Colors.black),

            // Play/pause icon overlay
            if (_showPlayPauseIcon && _isInitialized)
              Center(
                child: Container(
                  padding: EdgeInsets.all(20.w),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
                    size: 60.sp,
                    color: Colors.white,
                  ),
                ),
              ),

            // Video information overlay (top left)
            Positioned(
              left: 16.w,
              right: 80.w,
              top: 60.h,
              child: ShortsInfoOverlay(short: widget.short),
            ),

            // Action buttons overlay (right side)
            Positioned(
              right: 12.w,
              bottom: widget.short.productId != null ? 130.h : 50.h,
              child: ShortsActionButtons(short: widget.short),
            ),

            // Product card overlay (bottom)
            if (widget.short.productId != null && widget.short.productName != null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _ProductCard(short: widget.short),
              ),
          ],
        ),
      ),
    );
  }

  /// Builds error state UI with retry option
  Widget _buildError(colors) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64.sp, color: colors.error),
            SizedBox(height: 16.h),
            Text(
              _errorMessage,
              style: TextStyle(color: Colors.white70, fontSize: 16.sp),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.h),
            Text(
              'Swipe to skip',
              style: TextStyle(color: Colors.white54, fontSize: 12.sp),
            ),
            SizedBox(height: 16.h),
            ElevatedButton(
              onPressed: _initializeVideo,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.secondary,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Product card widget displayed at bottom of short
/// Shows product image, name, price, and shop button
class _ProductCard extends StatelessWidget {
  final CustomerShortEntity short;

  const _ProductCard({required this.short});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.9),
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.white.withOpacity(0.15),
              Colors.white.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            // Product image
            if (short.productImage != null && short.productImage!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.network(
                  short.productImage!,
                  width: 60.w,
                  height: 60.w,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60.w,
                    height: 60.w,
                    color: Colors.grey.shade800,
                    child: Icon(Icons.image, color: Colors.white54, size: 30.sp),
                  ),
                ),
              ),
            SizedBox(width: 12.w),

            // Product info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    short.productName ?? '',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  if (short.price != null)
                    Text(
                      'Rs. ${short.discountPrice ?? short.price!.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(width: 8.w),

            // Shop button
            GestureDetector(
              onTap: () => context.push('/product/${short.productId}'),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Shop',
                      style: TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w800,
                        fontSize: 12.sp,
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(Icons.arrow_forward_rounded, size: 16.sp, color: Colors.black87),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}