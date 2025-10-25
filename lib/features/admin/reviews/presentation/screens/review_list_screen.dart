import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/review_entity.dart';
import '../bloc/review_bloc.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../widgets/review_list_item.dart';
import '../widgets/review_shimmer.dart';
import '../widgets/review_statistics_card.dart';

class ReviewListScreen extends StatefulWidget {
  const ReviewListScreen({super.key});

  @override
  State<ReviewListScreen> createState() => _ReviewListScreenState();
}

class _ReviewListScreenState extends State<ReviewListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;

  Timer? _searchDebounceTimer;
  static const Duration _searchDebounceTime = Duration(milliseconds: 300);
  List<ReviewEntity> _filteredReviews = [];

  @override
  void initState() {
    super.initState();

    // Initialize animations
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

    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    _loadReviews();
    _loadStatistics();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  void _loadReviews() {
    final adminDataState = context.read<AdminDataBloc>().state;
    final reviewState = context.read<ReviewBloc>().state;

    if (adminDataState.reviews.isNotEmpty) {
      context.read<ReviewBloc>().add(SetAllReviewsEvent(adminDataState.reviews));
    } else if (reviewState is! AllReviewsLoaded) {
      context.read<ReviewBloc>().add(const LoadAllReviewsEvent());
      context.read<AdminDataBloc>().add(RefreshReviewsDataEvent());
    }
  }

  void _loadStatistics() {
    final adminDataState = context.read<AdminDataBloc>().state;
    final reviewState = context.read<ReviewBloc>().state;

    if (adminDataState.reviewStats != null) {
      context.read<ReviewBloc>().add(SetReviewStatisticsEvent(adminDataState.reviewStats!));
    } else if (reviewState is! ReviewStatisticsLoaded) {
      context.read<ReviewBloc>().add(const LoadReviewStatisticsEvent());
    }
  }

  void _filterReviews(String query, List<ReviewEntity> reviews) {
    setState(() {
      if (query.isEmpty) {
        _filteredReviews = reviews;
      } else {
        _filteredReviews = reviews.where((review) {
          return review.userName.toLowerCase().contains(query.toLowerCase()) ||
              review.commentEn.toLowerCase().contains(query.toLowerCase()) ||
              review.commentNp.toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  void _onSearchChanged(String query, List<ReviewEntity> reviews) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounceTime, () {
      _filterReviews(query, reviews);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _searchDebounceTimer?.cancel();
    final state = context.read<ReviewBloc>().state;
    if (state is AllReviewsLoaded) {
      _filterReviews('', state.reviews);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        if (_searchFocusNode.hasFocus) {
          _searchFocusNode.unfocus();
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: SafeArea(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: BlocListener<AdminDataBloc, AdminDataState>(
                    listenWhen: (previous, current) =>
                    previous.reviews != current.reviews,
                    listener: (context, adminState) {
                      if (adminState.reviews.isNotEmpty) {
                        final reviewState = context.read<ReviewBloc>().state;
                        if (reviewState is! ReviewLoading) {
                          context.read<ReviewBloc>().add(
                            SetAllReviewsEvent(adminState.reviews),
                          );
                        }
                      }
                    },
                    child: BlocConsumer<ReviewBloc, ReviewState>(
                      listener: (context, state) {
                        if (state is ReviewOperationSuccess) {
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
                        } else if (state is ReviewError) {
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
                        } else if (state is AllReviewsLoaded) {
                          _filterReviews(_searchController.text, state.reviews);
                        }
                      },
                      builder: (context, state) {
                        return RefreshIndicator(
                          onRefresh: () async {
                            _clearSearch();
                            context.read<ReviewBloc>().add(const RefreshReviewsEvent());
                            context.read<ReviewBloc>().add(const LoadReviewStatisticsEvent());
                            context.read<AdminDataBloc>().add(RefreshReviewsDataEvent());
                            await Future.delayed(const Duration(milliseconds: 1500));
                          },
                          color: colors.primary,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(24.w),
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeaderSection(context, l10n, state),
                                SizedBox(height: 24.h),
                                _buildSearchSection(context, state),
                                SizedBox(height: 24.h),
                                _buildStatisticsSection(context),
                                SizedBox(height: 32.h),
                                _buildContent(context, state, l10n),
                                SizedBox(height: 40.h),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context,
      AppLocalizations l10n,
      ReviewState state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int totalCount = 0;
    if (state is AllReviewsLoaded) {
      totalCount = state.reviews.length;
    }

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: colors.textPrimary.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : colors.textSecondary.withAlpha(25),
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
                  l10n.reviews,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Manage product reviews',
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
                  color: colors.primary.withAlpha(76),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.rate_review_rounded,
                  color: colors.surface,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  '$totalCount',
                  style: AppTextStyles.buttonLarge.copyWith(
                    color: colors.surface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(BuildContext context, ReviewState state) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int resultCount = _filteredReviews.isEmpty && _searchController.text.isEmpty
        ? (state is AllReviewsLoaded ? state.reviews.length : 0)
        : _filteredReviews.length;
    int totalCount = state is AllReviewsLoaded ? state.reviews.length : 0;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: colors.textPrimary.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : colors.textSecondary.withAlpha(25),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            decoration: InputDecoration(
              hintText: 'Search reviews by user name or comment...',
              hintStyle: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary.withAlpha(153),
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: colors.textSecondary,
                size: 22.sp,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                icon: Icon(
                  Icons.clear_rounded,
                  color: colors.textSecondary,
                  size: 22.sp,
                ),
                onPressed: _clearSearch,
              )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? colors.primary.withAlpha(38)
                      : colors.textSecondary.withAlpha(76),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? colors.primary.withAlpha(38)
                      : colors.textSecondary.withAlpha(76),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: colors.primary,
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: isDarkMode
                  ? colors.textSecondary.withAlpha(12)
                  : colors.textSecondary.withAlpha(25),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
            ),
            onChanged: (value) {
              if (state is AllReviewsLoaded) {
                _onSearchChanged(value, state.reviews);
              }
            },
          ),
          if (_searchController.text.isNotEmpty) ...[
            SizedBox(height: 12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Results: $resultCount / $totalCount',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextButton.icon(
                  onPressed: _clearSearch,
                  icon: Icon(Icons.clear_all_rounded, size: 16.sp),
                  label: const Text('Clear'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.primary,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 4.h,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatisticsSection(BuildContext context) {
    return BlocBuilder<ReviewBloc, ReviewState>(
      builder: (context, state) {
        if (state is ReviewStatisticsLoaded) {
          return ReviewStatisticsCard(statistics: state.statistics);
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildContent(
      BuildContext context,
      ReviewState state,
      AppLocalizations l10n,
      ) {
    if (state is ReviewLoading && state is! AllReviewsLoaded) {
      return const ReviewShimmerList();
    }

    if (state is AllReviewsLoaded) {
      final reviewsToShow = _filteredReviews.isEmpty && _searchController.text.isEmpty
          ? state.reviews
          : _filteredReviews;

      if (reviewsToShow.isEmpty) {
        if (_searchController.text.isNotEmpty) {
          return _buildNoSearchResults(context, l10n);
        }
        return _buildEmptyContent(context, l10n);
      }

      return _buildReviewsList(context, reviewsToShow);
    }

    if (state is ReviewError) {
      return _buildErrorContent(context, state, l10n);
    }

    return _buildEmptyContent(context, l10n);
  }

  Widget _buildReviewsList(BuildContext context, List<ReviewEntity> reviews) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reviews.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return ReviewListItem(
          review: review,
          onTap: () {
            context.go('/admin/reviews/${review.id}');
          },
          onDelete: () {
            _showDeleteConfirmation(context, review);
          },
        );
      },
    );
  }

  Widget _buildNoSearchResults(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: colors.textPrimary.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : colors.textSecondary.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No reviews match your search',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Try different keywords',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: _clearSearch,
              icon: Icon(Icons.clear_rounded, size: 18.sp),
              label: const Text('Clear Search'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.surface,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyContent(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: colors.textPrimary.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : colors.textSecondary.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.rate_review_outlined,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No reviews found',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'No reviews to display',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorContent(
      BuildContext context,
      ReviewError state,
      AppLocalizations l10n,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: colors.textPrimary.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.error.withAlpha(76)
                : colors.error.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              'Failed to load reviews',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              state.message,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () {
                _loadReviews();
                _loadStatistics();
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.surface,
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, ReviewEntity review) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierColor: colors.textPrimary.withAlpha(180),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: colors.error,
              size: 24.sp,
            ),
            SizedBox(width: 12.w),
            Text(
              'Delete Review',
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete this review by ${review.userName}?',
          style: AppTextStyles.bodyLarge.copyWith(
            color: colors.textPrimary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel,
              style: AppTextStyles.button.copyWith(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ReviewBloc>().add(
                DeleteReviewEvent(id: review.id),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              l10n.delete,
              style: AppTextStyles.button.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}