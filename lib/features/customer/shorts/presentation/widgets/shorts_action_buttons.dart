import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/services/permission_service.dart';
import '../../domain/entities/short_entity.dart';
import '../bloc/downloads/download_bloc.dart';
import '../bloc/downloads/download_event.dart';

/// Vertical action buttons overlay for shorts
/// Includes view count, share, download, and downloads manager buttons
class ShortsActionButtons extends StatelessWidget {
  final CustomerShortEntity short;

  const ShortsActionButtons({
    Key? key,
    required this.short,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // View count display
        _ActionButton(
          icon: Icons.visibility_outlined,
          label: _formatCount(short.viewCount),
          color: Colors.white,
          onTap: null,
        ),

        SizedBox(height: 20.h),

        // Share button
        _ActionButton(
          icon: Icons.share,
          label: 'Share',
          onTap: () => _shareShort(context),
        ),

        SizedBox(height: 20.h),

        // Download/Save button
        _ActionButton(
          icon: short.isDownloaded
              ? Icons.download_done
              : Icons.download_outlined,
          label: short.isDownloaded ? 'Saved' : 'Save',
          color: short.isDownloaded ? Colors.green : Colors.white,
          onTap: short.isDownloaded ? null : () => _downloadShort(context),
        ),

        SizedBox(height: 20.h),

        // Downloads manager button
        _ActionButton(
          icon: Icons.folder_outlined,
          label: 'My Saves',
          onTap: () => context.push('/profile/downloads'),
        ),
      ],
    );
  }

  /// Initiates short download with permission handling
  Future<void> _downloadShort(BuildContext context) async {
    try {
      // Request storage permission before downloading
      final hasPermission = await PermissionService.hasStoragePermission();

      if (!hasPermission) {
        final granted = await PermissionService.requestStoragePermission();

        if (!granted) {
          // Check if permission was permanently denied
          final isPermanentlyDenied = await PermissionService.isPermissionPermanentlyDenied();

          if (isPermanentlyDenied && context.mounted) {
            _showPermissionDeniedDialog(context);
          } else if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('❌ Storage permission is required to download videos'),
                backgroundColor: Colors.red,
                duration: Duration(seconds: 3),
              ),
            );
          }
          return;
        }
      }

      // Permission granted, start download
      if (context.mounted) {
        context.read<DownloadBloc>().add(
          DownloadStartEvent(
            shortId: short.id,
            videoUrl: short.videoUrl,
            title: short.title,
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.download, color: Colors.white),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text('📥 Downloading "${short.title}"'),
                ),
              ],
            ),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.black87,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Failed to start download'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Shows dialog prompting user to enable permission in settings
  void _showPermissionDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Permission Required'),
        content: const Text(
          'Storage permission is required to download videos. '
              'Please grant permission in app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              PermissionService.openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  /// Shares short video with formatted text
  void _shareShort(BuildContext context) async {
    try {
      final shareText = '''
Check out this amazing video: ${short.title}

${short.description.isNotEmpty ? '${short.description}\n\n' : ''}${short.productId != null ? 'Shop now: [Product Link]\n\n' : ''}Watch on QuickCart App!
      ''';

      await Share.share(
        shareText,
        subject: short.title,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to share')),
        );
      }
    }
  }

  /// Formats large numbers to readable format (K, M)
  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}

/// Individual action button widget with icon and label
class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon with semi-transparent background
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.black26,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color ?? Colors.white,
              size: 26.sp,
            ),
          ),
          SizedBox(height: 4.h),

          // Label text
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}