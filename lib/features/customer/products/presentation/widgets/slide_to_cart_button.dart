import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/resources/app_text_styles.dart';

class SlideToCartButton extends StatefulWidget {
  final VoidCallback onSlideComplete;
  final bool isDarkMode;
  final String text;
  final bool enabled;

  const SlideToCartButton({
    Key? key,
    required this.onSlideComplete,
    required this.isDarkMode,
    this.text = 'Slide to Add to Cart',
    this.enabled = true,
  }) : super(key: key);

  @override
  State<SlideToCartButton> createState() => _SlideToCartButtonState();
}

class _SlideToCartButtonState extends State<SlideToCartButton>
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
    if (_isCompleted || !widget.enabled) return;

    setState(() {
      _dragPosition += details.delta.dx;
      _dragPosition = _dragPosition.clamp(0.0, _getMaxDragDistance());
    });
  }

  void _onHorizontalDragEnd(DragEndDetails details) {
    if (_isCompleted || !widget.enabled) return;

    if (_dragPosition >= _getMaxDragDistance() * 0.85) {
      setState(() {
        _isCompleted = true;
        _dragPosition = _getMaxDragDistance();
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        widget.onSlideComplete();
        // Reset after callback
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _isCompleted = false;
              _dragPosition = 0.0;
            });
          }
        });
      });
    } else {
      setState(() {
        _dragPosition = 0.0;
      });
    }
  }

  double _getMaxDragDistance() {
    return 1.sw - 190.w;
  }

  @override
  Widget build(BuildContext context) {
    final outerBgColor = widget.isDarkMode ? Colors.white : Colors.black;
    final buttonBgColor = widget.isDarkMode ? Colors.black : Colors.white;
    final buttonTextColor = widget.isDarkMode ? Colors.white : Colors.black;
    final chevronColor = widget.isDarkMode ? Colors.black : Colors.white;

    final opacity = widget.enabled ? 1.0 : 0.5;

    return Opacity(
      opacity: opacity,
      child: Container(
        height: 64.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: outerBgColor,
          borderRadius: BorderRadius.circular(32.r),
        ),
        child: Stack(
          children: [
            // Chevron indicators
            if (!_isCompleted && widget.enabled)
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
                        final baseOpacity = (index + 1) / 4;
                        final opacity = baseOpacity * _pulseAnimation.value;
                        final size = 14.0 + (index * 3.0);

                        return Padding(
                          padding: EdgeInsets.only(left: 2.w),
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
              left: _dragPosition + 4.w,
              top: 4.h,
              bottom: 4.h,
              child: GestureDetector(
                onHorizontalDragUpdate:
                widget.enabled ? _onHorizontalDragUpdate : null,
                onHorizontalDragEnd:
                widget.enabled ? _onHorizontalDragEnd : null,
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
                        Icon(
                          _isCompleted
                              ? Icons.check
                              : Icons.shopping_cart_outlined,
                          color: buttonTextColor,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          _isCompleted ? 'Added!' : widget.text,
                          style: AppTextStyles.buttonLarge.copyWith(
                            color: buttonTextColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}