import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../domain/entities/shorts_entity.dart';
import '../cubit/video_player_cubit.dart';
import '../widgets/shorts_video_player.dart';

class ShortCard extends StatefulWidget {
  final ShortEntity short;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ShortCard({
    super.key,
    required this.short,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<ShortCard> createState() => _ShortCardState();
}

class _ShortCardState extends State<ShortCard> {
  bool _isHovered = false;
  bool _isVideoPlaying = false;
  VideoPlayerCubit? _videoPlayerCubit;
  bool _isInitializingVideo = false;

  @override
  void dispose() {
    _disposeVideoPlayer();
    super.dispose();
  }

  void _disposeVideoPlayer() {
    if (_videoPlayerCubit != null) {
      _videoPlayerCubit!.close();
      _videoPlayerCubit = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return MouseRegion(
      onEnter: (_) {
        if (mounted) setState(() => _isHovered = true);
      },
      onExit: (_) {
        if (mounted) setState(() => _isHovered = false);
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          border: Border.all(
            color: _isHovered
                ? colors.primary.withOpacity(0.5)
                : (isDarkMode
                ? colors.primary.withOpacity(0.15)
                : Colors.grey.withOpacity(0.1)),
            width: _isHovered ? 2 : 1,
          ),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withOpacity(_isHovered ? 0.15 : 0.08),
                blurRadius: _isHovered ? 20 : 15,
                spreadRadius: _isHovered ? 2 : 0,
                offset: Offset(0, _isHovered ? 8 : 5),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Video/Thumbnail Section
            Expanded(
              flex: 3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video player or thumbnail
                  _buildVideoSection(),

                  // Gradient overlay (only when not playing)
                  if (!_isVideoPlaying)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20.r),
                            topRight: Radius.circular(20.r),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Play button overlay
                  if (!_isVideoPlaying && !_isInitializingVideo)
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _startVideoPlayback,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(20.r),
                            topRight: Radius.circular(20.r),
                          ),
                          child: Center(
                            child: Container(
                              width: 60.w,
                              height: 60.h,
                              decoration: BoxDecoration(
                                color: colors.primary.withOpacity(0.9),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.primary.withOpacity(0.5),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.play_arrow_rounded,
                                color: Colors.white,
                                size: 36.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),

                  // Loading indicator
                  if (_isInitializingVideo)
                    Positioned.fill(
                      child: Container(
                        color: Colors.black.withOpacity(0.5),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: colors.primary,
                            strokeWidth: 3,
                          ),
                        ),
                      ),
                    ),

                  // Action buttons
                  Positioned(
                    top: 12.h,
                    right: 12.w,
                    child: Row(
                      children: [
                        _buildActionButton(
                          Icons.edit_rounded,
                          colors.primary,
                          widget.onEdit,
                        ),
                        SizedBox(width: 8.w),
                        _buildActionButton(
                          Icons.delete_rounded,
                          colors.error,
                          widget.onDelete,
                        ),
                      ],
                    ),
                  ),

                  // Stats badges
                  if (!_isVideoPlaying)
                    Positioned(
                      bottom: 12.h,
                      left: 12.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStatsBadge(
                            '${_formatCount(widget.short.viewCount)} views',
                            Icons.visibility_rounded,
                            colors.primary,
                          ),
                          SizedBox(height: 6.h),
                          _buildStatsBadge(
                            '${_formatCount(widget.short.likeCount)} likes',
                            Icons.favorite_rounded,
                            Colors.red,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),

            // Content Section
            Expanded(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // English Title
                    Text(
                      widget.short.titleEn.isNotEmpty
                          ? widget.short.titleEn
                          : 'No Title',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4.h),

                    // Nepali Title
                    if (widget.short.titleNp.isNotEmpty)
                      Text(
                        widget.short.titleNp,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                    // Product badge
                    if (widget.short.productId.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6.r),
                          border: Border.all(
                            color: colors.primary.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.shopping_bag_rounded,
                              size: 14.sp,
                              color: colors.primary,
                            ),
                            SizedBox(width: 4.w),
                            Flexible(
                              child: Text(
                                widget.short.productName.isNotEmpty
                                    ? widget.short.productName
                                    : 'Product Linked',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  color: colors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Description
                    if (widget.short.descriptionEn.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Expanded(
                        child: Text(
                          widget.short.descriptionEn,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: colors.textSecondary.withOpacity(0.9),
                            height: 1.4,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoSection() {
    if (_isVideoPlaying && _videoPlayerCubit != null) {
      return ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        child: BlocProvider.value(
          value: _videoPlayerCubit!,
          child: ShortsVideoPlayer(
            videoUrl: widget.short.videoUrl,
            thumbnailUrl: widget.short.thumbnailUrl,
            autoPlay: true,
            showControls: true,
            onClose: _stopVideoPlayback,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.r),
              topRight: Radius.circular(20.r),
            ),
          ),
        ),
      );
    } else {
      // Show thumbnail
      return ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        child: widget.short.thumbnailUrl.isNotEmpty
            ? Image.network(
          widget.short.thumbnailUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildPlaceholder();
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildLoadingPlaceholder();
          },
        )
            : _buildPlaceholder(),
      );
    }
  }

  Widget _buildPlaceholder() {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withOpacity(0.3),
            colors.primary.withOpacity(0.1),
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.video_library_rounded,
              size: 48.sp,
              color: colors.primary.withOpacity(0.7),
            ),
            SizedBox(height: 8.h),
            Text(
              'No Thumbnail',
              style: TextStyle(
                color: colors.primary.withOpacity(0.7),
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingPlaceholder() {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withOpacity(0.2),
            colors.primary.withOpacity(0.05),
          ],
        ),
      ),
      child: Center(
        child: CircularProgressIndicator(
          color: colors.primary,
          strokeWidth: 2,
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8.r),
          child: Padding(
            padding: EdgeInsets.all(8.w),
            child: Icon(
              icon,
              color: color,
              size: 18.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsBadge(String text, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(6.r),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 4.w),
          Text(
            text,
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    } else {
      return count.toString();
    }
  }

  void _startVideoPlayback() {
    if (_isInitializingVideo || _isVideoPlaying) {
      
      return;
    }

    if (widget.short.videoUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Video URL is not available')),
      );
      return;
    }

    

    setState(() {
      _isInitializingVideo = true;
    });

    // Create and initialize video player
    _videoPlayerCubit = VideoPlayerCubit();
    _videoPlayerCubit!.initialize(widget.short.videoUrl).then((_) {
      if (mounted) {
        setState(() {
          _isVideoPlaying = true;
          _isInitializingVideo = false;
        });
      }
    }).catchError((error) {
      
      if (mounted) {
        setState(() {
          _isInitializingVideo = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load video: $error')),
        );
      }
    });
  }

  void _stopVideoPlayback() {
    

    if (mounted) {
      setState(() {
        _isVideoPlaying = false;
        _isInitializingVideo = false;
      });
    }

    _disposeVideoPlayer();
  }
}