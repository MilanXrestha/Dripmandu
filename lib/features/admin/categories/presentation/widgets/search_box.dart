import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';

/// A modern search box widget for filtering categories.
///
/// This widget provides a search input field with visual feedback for focus states,
/// a clear button with animations, and a display of search result information.
/// It allows users to enter search queries and view results dynamically.
class SearchBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final Function(String) onChanged;
  final VoidCallback onClear;
  final bool isSearching;
  final int resultCount;
  final int totalCount;

  const SearchBox({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onChanged,
    required this.onClear,
    this.isSearching = false,
    this.resultCount = 0,
    this.totalCount = 0,
  });

  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  bool _showClearButton = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers for clear button animation
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Scale animation for the clear button
    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Opacity animation for the clear button
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // Listen to text changes in the controller to show or hide the clear button
    widget.controller.addListener(_onTextChanged);

    // Listen to focus changes in the focus node for visual feedback
    widget.focusNode.addListener(_onFocusChanged);

    // Initialize the clear button visibility based on the controller's text
    _showClearButton = widget.controller.text.isNotEmpty;
    if (_showClearButton) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    // Clean up listeners and animation controller
    widget.controller.removeListener(_onTextChanged);
    widget.focusNode.removeListener(_onFocusChanged);
    _animationController.dispose();
    super.dispose();
  }

  /// Handles changes in focus to trigger UI updates.
  void _onFocusChanged() {
    // Force a rebuild when the focus state changes
    setState(() {});
  }

  /// Handles text changes in the search input to show/hide the clear button.
  void _onTextChanged() {
    final hasText = widget.controller.text.isNotEmpty;

    // Update the visibility of the clear button and animate its appearance/disappearance
    if (hasText != _showClearButton) {
      setState(() {
        _showClearButton = hasText;
      });

      // Start or reverse animation based on text availability
      if (hasText) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    }
  }

  /// Clears the search input field and triggers the corresponding callback.
  void _handleClear() {
    widget.controller.clear();
    widget.onClear();
    widget.focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode
            ? colors.surface.withAlpha(204) // Alpha 0.8 for dark mode
            : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: widget.focusNode.hasFocus
              ? colors.primary
              : colors.textPrimary.withAlpha(25), // Alpha 0.1 when not focused
          width: widget.focusNode.hasFocus ? 2 : 1,
        ),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(13), // Subtle shadow for light mode
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          if (widget.focusNode.hasFocus)
            BoxShadow(
              color: colors.primary.withAlpha(51), // Shadow when focused
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main search input field
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            child: Row(
              children: [
                // Search icon with animation based on focus
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    Icons.search_rounded,
                    color: widget.focusNode.hasFocus
                        ? colors.primary
                        : colors.textSecondary,
                    size: 20.sp,
                  ),
                ),

                SizedBox(width: 12.w),

                // Text field without borders
                Expanded(
                  child: TextField(
                    controller: widget.controller,
                    focusNode: widget.focusNode,
                    onChanged: widget.onChanged,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textSecondary,
                      ),
                      // No borders for the text field
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      filled: false,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                  ),
                ),

                // Show loading indicator when searching
                if (widget.isSearching) ...[
                  SizedBox(width: 8.w),
                  SizedBox(
                    width: 16.w,
                    height: 16.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                    ),
                  ),
                ],

                // Clear button with animation when text is entered
                if (_showClearButton)
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Opacity(
                          opacity: _opacityAnimation.value,
                          child: Container(
                            margin: EdgeInsets.only(left: 8.w),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                onTap: _handleClear,
                                borderRadius: BorderRadius.circular(20.r),
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: colors.textSecondary.withAlpha(38),
                                    // Clear button background
                                    borderRadius: BorderRadius.circular(20.r),
                                  ),
                                  child: Icon(
                                    Icons.close_rounded,
                                    color: colors.textSecondary,
                                    size: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),

          // Display search results information if text is entered and not searching
          if (widget.controller.text.isNotEmpty && !widget.isSearching)
            Container(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 12.h),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 14.sp,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    widget.resultCount == 0
                        ? 'No results found'
                        : '${widget.resultCount} of ${widget.totalCount} categories',
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
