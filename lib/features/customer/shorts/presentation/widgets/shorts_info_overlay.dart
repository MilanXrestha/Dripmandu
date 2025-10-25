import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../domain/entities/short_entity.dart';

/// Information overlay displaying short title and description
/// Positioned over video with drop shadow for readability
class ShortsInfoOverlay extends StatelessWidget {
  final CustomerShortEntity short;
  final bool showProduct;

  const ShortsInfoOverlay({
    Key? key,
    required this.short,
    this.showProduct = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Title with shadow for contrast
        Text(
          short.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 8,
              ),
            ],
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),

        // Description if available
        if (short.description.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            short.description,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14.sp,
              shadows: [
                Shadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 4,
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ],
    );
  }
}