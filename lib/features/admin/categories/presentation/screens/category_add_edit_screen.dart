import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../../domain/entities/category_entity.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../widgets/category_form.dart';
import '../widgets/category_form_shimmer.dart';

/// Screen for adding or editing a category.
///
/// This screen supports both creating a new category and editing an existing one.
/// It manages loading states, form validation, and handles submission.
class CategoryAddEditScreen extends StatefulWidget {
  /// The category object to edit (if provided directly).
  final CategoryEntity? category;

  /// The ID of the category to edit (if not provided directly).
  final String? id;

  const CategoryAddEditScreen({super.key, this.category, this.id});

  @override
  State<CategoryAddEditScreen> createState() => _CategoryAddEditScreenState();
}

class _CategoryAddEditScreenState extends State<CategoryAddEditScreen>
    with TickerProviderStateMixin {
  /// The category being edited (loaded from ID or passed directly).
  CategoryEntity? _category;

  /// Indicates whether the category is currently being loaded.
  bool _isLoadingCategory = false;

  /// Indicates whether the category is currently being saved.
  bool _isSavingCategory = false;

  /// Animation controllers for entrance animations.
  late AnimationController _animationController;

  /// Animation for fading in the screen content.
  late Animation<double> _fadeAnimation;

  /// Animation for sliding in the screen content.
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animations for entrance effects
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();

    // Initialize category from widget or load it
    if (widget.category != null) {
      _category = widget.category;
    } else if (widget.id != null && widget.id!.isNotEmpty) {
      // Try to get category from AdminDataBloc first
      final adminDataState = context.read<AdminDataBloc>().state;

      CategoryEntity? existingCategory;
      try {
        existingCategory = adminDataState.categories.firstWhere(
          (category) => category.id == widget.id,
        );
      } catch (e) {
        existingCategory = null;
      }

      if (existingCategory != null && existingCategory.id.isNotEmpty) {
        _category = existingCategory;
      } else {
        // If not found in AdminDataBloc, load from API
        _isLoadingCategory = true;
        context.read<CategoryBloc>().add(GetCategoryEvent(id: widget.id!));
      }
    }
  }

  @override
  void dispose() {
    // Clean up animation controller to prevent memory leaks
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isEdit = _category != null || widget.id != null;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: colors.surface,
          body: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: BlocConsumer<CategoryBloc, CategoryState>(
                    listener: (context, state) {
                      if (state is CategoryLoaded) {
                        // Update state when category is loaded
                        setState(() {
                          _category = state.category;
                          _isLoadingCategory = false;
                        });
                      } else if (state is CategoryLoading) {
                        // Show loading state during create/update operations
                        if (state.operation == CategoryOperation.create ||
                            state.operation == CategoryOperation.update) {
                          setState(() {
                            _isSavingCategory = true;
                          });
                        }
                      } else if (state is CategoryOperationSuccess) {
                        // Handle successful operation
                        setState(() {
                          _isSavingCategory = false;
                        });

                        // Show success message
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message),
                            backgroundColor: colors.success,
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.all(16.r),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                        );
                        // Navigate back to category list
                        context.go('/admin/categories');
                      } else if (state is CategoryError) {
                        // Handle error state
                        setState(() {
                          _isLoadingCategory = false;
                          _isSavingCategory = false;
                        });

                        // Show error message
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(state.message),
                            backgroundColor: colors.error,
                            behavior: SnackBarBehavior.floating,
                            margin: EdgeInsets.all(16.r),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8.r),
                            ),
                          ),
                        );
                      }
                    },
                    builder: (context, state) {
                      return SingleChildScrollView(
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header section with title and back button
                            _buildHeaderSection(context, l10n, isEdit),
                            SizedBox(height: 32.h),
                            // Form content (shimmer or actual form)
                            _buildFormContent(context, state, l10n, isEdit),
                            SizedBox(height: 40.h),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),

        // Full-screen loading overlay for saving operations
        if (_isSavingCategory) _buildSavingOverlay(context),
      ],
    );
  }

  /// Builds the saving overlay shown during create or update operations.
  Widget _buildSavingOverlay(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.id != null || _category != null;

    return Container(
      color: Colors.black.withAlpha(128), // Alpha 0.5
      width: double.infinity,
      height: double.infinity,
      child: Center(
        child: Container(
          width: 220.w,
          padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 24.w),
          decoration: BoxDecoration(
            color: isDarkMode ? colors.surface : Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(51), // Alpha 0.2
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 40.w,
                height: 40.h,
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
                  strokeWidth: 3.w,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                isEdit ? 'Updating category...' : 'Creating category...',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds the header section with title and back button.
  Widget _buildHeaderSection(
    BuildContext context,
    AppLocalizations l10n,
    bool isEdit,
  ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20), // Alpha 0.08
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38) // Alpha 0.15
              : Colors.grey.withAlpha(25), // Alpha 0.1
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? l10n.editCategory : l10n.addCategory,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isEdit
                      ? 'Update category information'
                      : 'Create a new category',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withAlpha(76), // Alpha 0.3
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: InkWell(
              onTap: _isSavingCategory
                  ? null
                  : () => context.go('/admin/categories'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.arrow_back_rounded,
                    color: Colors.white,
                    size: 18.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    'Back',
                    style: AppTextStyles.button.copyWith(
                      color: Colors.white,
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the form content, displaying either a shimmer effect or the category form.
  Widget _buildFormContent(
    BuildContext context,
    CategoryState state,
    AppLocalizations l10n,
    bool isEdit,
  ) {
    // Show shimmer loading effect if the category is still loading
    if (_isLoadingCategory && _category == null) {
      return const CategoryFormShimmer();
    }

    // Show the actual form
    return CategoryForm(
      category: _category,
      isEdit: isEdit,
      isSubmitting: _isSavingCategory,
      onSubmit: (updatedCategory) {
        if (isEdit) {
          // Update existing category
          final categoryWithId = CategoryEntity(
            id: widget.id ?? _category?.id ?? '',
            nameEn: updatedCategory.nameEn,
            nameNp: updatedCategory.nameNp,
            descriptionEn: updatedCategory.descriptionEn,
            descriptionNp: updatedCategory.descriptionNp,
            imageUrl: updatedCategory.imageUrl,
            productCount: _category?.productCount ?? 0,
          );
          context.read<CategoryBloc>().add(
            UpdateCategoryEvent(category: categoryWithId),
          );
        } else {
          // Create new category
          context.read<CategoryBloc>().add(
            AddCategoryEvent(category: updatedCategory),
          );
        }
      },
      onCancel: () {
        if (!_isSavingCategory) {
          context.go('/admin/categories');
        }
      },
    );
  }
}
