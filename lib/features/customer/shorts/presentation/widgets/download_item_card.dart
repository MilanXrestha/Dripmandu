import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../domain/entities/download_item_entity.dart';
import '../screens/downloaded_video_player_screen.dart';

/// Card widget displaying individual download item
/// Shows progress for active downloads and playback for completed ones
/// Supports pause, resume, cancel, delete, and retry operations
class DownloadItemCard extends StatelessWidget {
  final DownloadItemEntity download;
  final VoidCallback? onPause;
  final VoidCallback? onResume;
  final VoidCallback? onCancel;
  final VoidCallback? onDelete;
  final VoidCallback? onRetry;

  const DownloadItemCard({
    Key? key,
    required this.download,
    this.onPause,
    this.onResume,
    this.onCancel,
    this.onDelete,
    this.onRetry,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        // Highlight paused downloads with orange border
        side: download.status == DownloadStatus.paused
            ? BorderSide(color: Colors.orange.withOpacity(0.3), width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: download.status == DownloadStatus.completed
            ? () => _openInShortsPlayer(context)
            : null,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: title and action buttons
              Row(
                children: [
                  // Status indicator dot
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: BoxDecoration(
                      color: _getStatusDotColor(colors),
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 8.w),

                  // Title
                  Expanded(
                    child: Text(
                      download.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: download.status == DownloadStatus.paused
                            ? colors.textPrimary
                            : colors.textPrimary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  SizedBox(width: 8.w),

                  // Action buttons
                  _buildActionButtons(context, colors),
                ],
              ),

              SizedBox(height: 12.h),

              // Progress section for active downloads
              if (download.status == DownloadStatus.downloading ||
                  download.status == DownloadStatus.queued ||
                  download.status == DownloadStatus.paused)
                _buildProgressSection(colors, theme),

              // Status section for completed/failed/cancelled
              if (download.status == DownloadStatus.completed ||
                  download.status == DownloadStatus.failed ||
                  download.status == DownloadStatus.cancelled)
                _buildStatusSection(colors, theme),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds progress bar and download information for active downloads
  Widget _buildProgressSection(AppColors colors, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Progress bar with optional highlight for paused state
        Container(
          decoration: download.status == DownloadStatus.paused
              ? BoxDecoration(
            border: Border.all(color: Colors.orange.withOpacity(0.5), width: 1.5),
            borderRadius: BorderRadius.circular(4.r),
          )
              : null,
          padding: download.status == DownloadStatus.paused
              ? EdgeInsets.all(2.w)
              : EdgeInsets.zero,
          child: LinearPercentIndicator(
            lineHeight: 6.h,
            percent: download.progress.clamp(0.0, 1.0),
            backgroundColor: colors.surface,
            progressColor: _getProgressColor(colors),
            barRadius: Radius.circular(3.r),
            padding: EdgeInsets.zero,
            animation: download.status == DownloadStatus.downloading,
            animationDuration: 500,
          ),
        ),

        SizedBox(height: 8.h),

        // Status text and percentage
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status with icon
            Expanded(
              child: Row(
                children: [
                  Icon(
                    _getStatusIconForActive(),
                    size: 14.sp,
                    color: _getStatusColorForActive(colors),
                  ),
                  SizedBox(width: 6.w),
                  Expanded(
                    child: Text(
                      _getStatusText(),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _getStatusColorForActive(colors),
                        fontWeight: download.status == DownloadStatus.paused
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 8.w),

            // Percentage badge
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: _getProgressColor(colors).withOpacity(0.1),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                '${(download.progress * 100).toStringAsFixed(0)}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _getProgressColor(colors),
                  fontWeight: FontWeight.w700,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ],
        ),

        // Download speed indicator for active downloads
        if (download.status == DownloadStatus.downloading &&
            download.totalBytes > 0)
          Padding(
            padding: EdgeInsets.only(top: 4.h),
            child: Row(
              children: [
                Icon(
                  Icons.speed,
                  size: 10.sp,
                  color: colors.textSecondary.withOpacity(0.6),
                ),
                SizedBox(width: 4.w),
                Text(
                  'Downloading...',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary.withOpacity(0.8),
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  /// Builds status information for completed/failed/cancelled downloads
  Widget _buildStatusSection(AppColors colors, ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: _getStatusColor(colors).withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(),
            size: 16.sp,
            color: _getStatusColor(colors),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              _getStatusText(),
              style: theme.textTheme.bodySmall?.copyWith(
                color: _getStatusColor(colors),
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // File size badge for completed downloads
          if (download.status == DownloadStatus.completed &&
              download.totalBytes > 0) ...[
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: colors.success.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4.r),
              ),
              child: Text(
                _formatBytes(download.totalBytes),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.success,
                  fontWeight: FontWeight.w600,
                  fontSize: 10.sp,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds action buttons based on download status
  Widget _buildActionButtons(BuildContext context, AppColors appColors) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Pause button (only for downloading)
        if (download.status == DownloadStatus.downloading && onPause != null)
          _ActionButton(
            icon: Icons.pause_circle_filled,
            color: Colors.orange,
            tooltip: 'Pause',
            onPressed: onPause!,
          ),

        // Resume button (for paused)
        if (download.status == DownloadStatus.paused && onResume != null)
          _ActionButton(
            icon: Icons.play_circle_filled,
            color: Colors.green,
            tooltip: 'Resume',
            onPressed: onResume!,
          ),

        // Retry button (for failed with retry attempts remaining)
        if (download.status == DownloadStatus.failed &&
            download.canRetry &&
            onRetry != null)
          _ActionButton(
            icon: Icons.refresh,
            color: Colors.blue,
            tooltip: 'Retry',
            onPressed: onRetry!,
          ),

        // Cancel button (for active downloads including paused)
        if ((download.status == DownloadStatus.downloading ||
            download.status == DownloadStatus.queued ||
            download.status == DownloadStatus.paused) &&
            onCancel != null) ...[
          if (download.status == DownloadStatus.downloading ||
              download.status == DownloadStatus.paused)
            SizedBox(width: 4.w),
          _ActionButton(
            icon: Icons.close,
            color: Colors.red,
            tooltip: 'Cancel',
            onPressed: () => _showCancelConfirmation(context),
          ),
        ],

        // Delete button (for completed)
        if (download.status == DownloadStatus.completed && onDelete != null)
          _ActionButton(
            icon: Icons.delete_outline,
            color: Colors.red,
            tooltip: 'Delete',
            onPressed: () => _showDeleteConfirmation(context),
          ),
      ],
    );
  }

  /// Opens downloaded video in full-screen player
  void _openInShortsPlayer(BuildContext context) {
    if (download.localPath == null) return;

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DownloadedVideoPlayerScreen(
          videoPath: download.localPath!,
          title: download.title,
        ),
      ),
    );
  }

  /// Returns status indicator dot color based on download state
  Color _getStatusDotColor(AppColors appColors) {
    switch (download.status) {
      case DownloadStatus.queued:
        return appColors.textSecondary;
      case DownloadStatus.downloading:
        return appColors.secondary;
      case DownloadStatus.paused:
        return Colors.orange;
      case DownloadStatus.completed:
        return appColors.success;
      case DownloadStatus.failed:
        return appColors.error;
      case DownloadStatus.cancelled:
        return appColors.textSecondary;
    }
  }

  /// Returns progress bar color based on download state
  Color _getProgressColor(AppColors appColors) {
    switch (download.status) {
      case DownloadStatus.queued:
        return appColors.textSecondary;
      case DownloadStatus.downloading:
        return appColors.secondary;
      case DownloadStatus.paused:
        return Colors.orange;
      default:
        return appColors.secondary;
    }
  }

  /// Returns icon for active download states
  IconData _getStatusIconForActive() {
    switch (download.status) {
      case DownloadStatus.queued:
        return Icons.schedule;
      case DownloadStatus.downloading:
        return Icons.download;
      case DownloadStatus.paused:
        return Icons.pause_circle;
      default:
        return Icons.info;
    }
  }

  /// Returns color for active download states
  Color _getStatusColorForActive(AppColors appColors) {
    switch (download.status) {
      case DownloadStatus.queued:
        return appColors.textSecondary;
      case DownloadStatus.downloading:
        return appColors.secondary;
      case DownloadStatus.paused:
        return Colors.orange;
      default:
        return appColors.textPrimary;
    }
  }

  /// Returns human-readable status text with progress information
  String _getStatusText() {
    switch (download.status) {
      case DownloadStatus.queued:
        return 'Queued for download';

      case DownloadStatus.downloading:
        if (download.totalBytes > 0) {
          return 'Downloading ${_formatBytes(download.downloadedBytes)} / ${_formatBytes(download.totalBytes)}';
        }
        return 'Downloading...';

      case DownloadStatus.paused:
        if (download.totalBytes > 0) {
          return 'Paused at ${_formatBytes(download.downloadedBytes)} / ${_formatBytes(download.totalBytes)}';
        }
        return 'Paused';

      case DownloadStatus.completed:
        return 'Tap to play';

      case DownloadStatus.failed:
        if (download.errorMessage != null && download.errorMessage!.isNotEmpty) {
          return 'Failed: ${download.errorMessage}';
        }
        return 'Download failed';

      case DownloadStatus.cancelled:
        return 'Download cancelled';
    }
  }

  /// Returns status icon for completed/failed/cancelled states
  IconData _getStatusIcon() {
    switch (download.status) {
      case DownloadStatus.completed:
        return Icons.check_circle;
      case DownloadStatus.failed:
        return Icons.error;
      case DownloadStatus.cancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  /// Returns status color for completed/failed/cancelled states
  Color _getStatusColor(AppColors appColors) {
    switch (download.status) {
      case DownloadStatus.completed:
        return appColors.success;
      case DownloadStatus.failed:
        return appColors.error;
      case DownloadStatus.cancelled:
        return appColors.textSecondary;
      default:
        return appColors.textPrimary;
    }
  }

  /// Formats bytes to human-readable string with units
  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    var size = bytes.toDouble();

    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }

    return '${size.toStringAsFixed(1)} ${suffixes[i]}';
  }

  /// Shows confirmation dialog before cancelling download
  void _showCancelConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8.w),
            const Text('Cancel Download'),
          ],
        ),
        content: Text(
          download.status == DownloadStatus.paused
              ? 'Are you sure you want to cancel this paused download? Progress will be lost.'
              : 'Are you sure you want to cancel this download? Progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, Keep It'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onCancel?.call();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  /// Shows confirmation dialog before deleting completed download
  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red),
            SizedBox(width: 8.w),
            const Text('Delete Download'),
          ],
        ),
        content: const Text(
          'Are you sure you want to delete this downloaded video? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete?.call();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

/// Custom circular action button widget
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String tooltip;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.color,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(20.r),
          child: Container(
            padding: EdgeInsets.all(6.w),
            child: Icon(
              icon,
              size: 22.sp,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}