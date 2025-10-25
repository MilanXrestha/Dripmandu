import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/resources/app_text_styles.dart';

class SlideToStartButton extends StatefulWidget {
  final VoidCallback onSlideComplete;
  final bool isDarkMode;
  final String text;

  const SlideToStartButton({
    Key? key,
    required this.onSlideComplete,
    required this.isDarkMode,
    this.text = 'Get Started',
  }) : super(key: key);

  @override
  State<SlideToStartButton> createState() => _SlideToStartButtonState();
}

class _SlideToStartButtonState extends State<SlideToStartButton>
    with TickerProviderStateMixin {
  double _dragPosition = 0.0;
  bool _isCompleted = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onHorizontalDragUpdate(DragUpdateDetails details) {
    if (_isCompleted) return;

    setState(() {
      _dragPosition += details.delta.dx;
      _dragPosition = _dragPosition.clamp(0.0, _getMaxDragDistance());
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_isCompleted) return;

    if (_dragPosition >= _getMaxDragDistance() * 0.85) {
      // Slide completed
      setState(() {
        _isCompleted = true;
        _dragPosition = _getMaxDragDistance();
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        widget.onSlideComplete();
      });
    } else {
      // Bounce back
      setState(() {
        _dragPosition = 0.0;
      });
    }
  }

  double _getMaxDragDistance() {
    // Calculate max drag distance (container width - button width - padding on both sides)
    // Container width = screen width, Button width ≈ 150w, Padding = 8w on each side
    return 1.sw - 166.w; // Leaves room for button and padding
  }

  @override
  Widget build(BuildContext context) {
    final maxDrag = _getMaxDragDistance();

    // Color scheme based on mode
    // Light mode: Black outer, white button with black text
    // Dark mode: White outer, black button with white text
    final outerBgColor = widget.isDarkMode ? Colors.white : Colors.black;
    final buttonBgColor = widget.isDarkMode ? Colors.black : Colors.white;
    final buttonTextColor = widget.isDarkMode ? Colors.white : Colors.black;
    final chevronColor = widget.isDarkMode ? Colors.black : Colors.white;

    return Container(
      height: 64.h,
      width: double.infinity,
      decoration: BoxDecoration(
        color: outerBgColor,
        borderRadius: BorderRadius.circular(32.r),
      ),
      child: Stack(
        children: [
          // Chevron indicators on the right
          if (!_isCompleted)
            Positioned(
              right: 20.w,
              top: 0,
              bottom: 0,
              child: AnimatedBuilder(
                animation: _pulseAnimation,
                builder: (context, child) {
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: List.generate(4, (index) {
                      // Opacity from dim to bright
                      final baseOpacity = (index + 1) / 4; // 0.25, 0.5, 0.75, 1.0
                      final opacity = baseOpacity * _pulseAnimation.value;

                      // Size from thin to thick
                      final size = 24.0 + (index * 2.0); // 24, 26, 28, 30

                      return Padding(
                        padding: EdgeInsets.only(left: 1.w),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          color: chevronColor.withOpacity(opacity),
                          size: size.sp,
                        ),
                      );
                    }),
                  );
                },
              ),
            ),

          // Success icon
          if (_isCompleted)
            Center(
              child: Icon(
                Icons.check_circle_rounded,
                color: chevronColor,
                size: 32.sp,
              ),
            ),

          // Draggable button
          AnimatedPositioned(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            left: _dragPosition + 4.w, // 4w padding from left
            top: 4.h, // Equal padding from top
            bottom: 4.h, // Equal padding from bottom - ensures vertical centering
            child: GestureDetector(
              onHorizontalDragUpdate: _onHorizontalDragUpdate,
              onHorizontalDragEnd: _onHorizontalDragEnd,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                decoration: BoxDecoration(
                  color: buttonBgColor,
                  borderRadius: BorderRadius.circular(28.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _isCompleted ? 'Welcome!' : widget.text,
                        style: AppTextStyles.buttonLarge.copyWith(
                          color: buttonTextColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                        ),
                      ),
                      if (!_isCompleted) ...[
                        SizedBox(width: 8.w),
                        Icon(
                          Icons.arrow_forward_rounded,
                          color: buttonTextColor,
                          size: 20.sp,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}