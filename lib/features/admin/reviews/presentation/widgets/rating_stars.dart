import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RatingStars extends StatelessWidget {
  final int rating;
  final double size;
  final Color color;
  final Color emptyColor;

  const RatingStars({
    Key? key,
    required this.rating,
    this.size = 16.0,
    this.color = Colors.amber,
    this.emptyColor = Colors.grey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: index < rating ? color : emptyColor,
          size: size.sp,
        );
      }),
    );
  }
}