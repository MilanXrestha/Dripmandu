import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../domain/entities/short_entity.dart';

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
      ],
    );
  }

  /// Shares short video with formatted text
  void _shareShort(BuildContext context) async {
    try {
      final shareText = '''
Check out this amazing video: ${short.title}

${short.description.isNotEmpty ? '${short.description}\n\n' : ''}${short.productId != null ? 'Shop now: [Product Link]\n\n' : ''}Watch on Esports App!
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