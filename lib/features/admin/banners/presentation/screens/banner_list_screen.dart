import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/banner_entity.dart';
import '../bloc/banner_bloc.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/banner_event.dart';
import '../bloc/banner_state.dart';
import '../widgets/banner_card.dart';
import '../widgets/banner_shimmer.dart';

/// Screen that displays a list of all banners.
///
/// This screen supports refreshing and provides actions for creating,
/// editing, and deleting banners.
class BannerListScreen extends StatefulWidget {
  const BannerListScreen({super.key});

  @override
  State<BannerListScreen> createState() => _BannerListScreenState();
}

class _BannerListScreenState extends State<BannerListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller for fade and slide effects
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Configure fade animation for smooth appearance
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    // Configure slide animation for vertical transition
    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    // Start the animation
    _animationController.forward();

    // Load banners when the screen initializes
    _loadBanners();
  }

  /// Loads banners from AdminDataBloc or triggers API fetch if necessary.
  void _loadBanners() {
    final adminDataState = context.read<AdminDataBloc>().state;
    final bannerState = context.read<BannerBloc>().state;

    if (adminDataState.banners.isNotEmpty) {
      // Set banners from AdminDataBloc if available
      context.read<BannerBloc>().add(SetBannersEvent(adminDataState.banners));
    } else if (bannerState is! BannersLoaded) {
      // Fetch banners from API and refresh AdminDataBloc
      context.read<BannerBloc>().add(const LoadBannersEvent());
      context.read<AdminDataBloc>().add(RefreshBannersDataEvent());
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return BlocListener<AdminDataBloc, AdminDataState>(
      // Listen for changes in banners from AdminDataBloc
      listenWhen: (previous, current) => previous.banners != current.banners,
      listener: (context, adminState) {
        if (adminState.banners.isNotEmpty) {
          final bannerState = context.read<BannerBloc>().state;
          // Update BannerBloc with new banners if not loading
          if (bannerState is! BannerLoading &&
              bannerState is! BannerOperationLoading) {
            context.read<BannerBloc>().add(SetBannersEvent(adminState.banners));
          }
        }
      },
      child: Scaffold(
        backgroundColor: colors.background,
        body: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: BlocConsumer<BannerBloc, BannerState>(
                  // Handle success and error states for banner operations
                  listener: (context, state) {
                    if (state is BannerOperationSuccess) {
                      // Show success message in a snackbar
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

                      // Refresh banners data after a successful operation
                      if (state.operation != BannerOperation.none) {
                        context.read<AdminDataBloc>().add(
                          RefreshBannersDataEvent(),
                        );
                      }
                    } else if (state is BannerError) {
                      // Show error message in a snackbar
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
                    return Stack(
                      children: [
                        // Enable pull-to-refresh functionality
                        RefreshIndicator(
                          onRefresh: () async {
                            // Trigger banner refresh in both blocs
                            context.read<BannerBloc>().add(
                              const RefreshBannersEvent(),
                            );
                            context.read<AdminDataBloc>().add(
                              RefreshBannersDataEvent(),
                            );
                          },
                          color: colors.primary,
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Build header with title and banner count
                                _buildHeaderSection(context, l10n, state),
                                SizedBox(height: 32.h),
                                // Build main content based on state
                                _buildContent(context, state, l10n),
                                SizedBox(height: 100.h), // Extra space for FAB
                              ],
                            ),
                          ),
                        ),

                        // Display loading overlay during CRUD operations
                        if (state is BannerOperationLoading)
                          _buildOperationLoadingOverlay(context, state),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
        // Floating action button for adding new banners
        floatingActionButton: _buildFloatingActionButton(context, l10n),
      ),
    );
  }

  /// Builds a loading overlay displayed during CRUD operations.
  Widget _buildOperationLoadingOverlay(
    BuildContext context,
    BannerOperationLoading state,
  ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    // Determine loading message based on operation type
    String message = '';
    switch (state.operation) {
      case BannerOperation.create:
        message = l10n.creatingProduct;
        break;
      case BannerOperation.update:
        message = l10n.updatingProduct;
        break;
      case BannerOperation.delete:
        message = l10n.deleteBanner;
        break;
      default:
        message = l10n.loading;
    }

    return Container(
      color: Colors.black.withOpacity(0.5),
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
                color: Colors.black.withOpacity(0.2),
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
                message,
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

  /// Builds the header section containing the title and banner count.
  Widget _buildHeaderSection(
    BuildContext context,
    AppLocalizations l10n,
    BannerState state,
  ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).languageCode;

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withOpacity(0.15)
              : Colors.grey.withOpacity(0.1),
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
                  l10n.banners,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  l10n.manageBanners ??
                      'Manage promotional banners and hero images',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Display banner count with icon
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.view_carousel_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  _getBannerCount(state, locale),
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Retrieves the formatted banner count based on the current state.
  String _getBannerCount(BannerState state, String locale) {
    int count = 0;
    if (state is BannersLoaded) {
      count = state.banners.length;
    } else if (state is BannerOperationLoading) {
      count = state.currentBanners.length;
    }
    // Format number according to locale
    return NumberFormatUtils.formatNumber(count, locale);
  }

  /// Builds the main content area based on the current state.
  Widget _buildContent(
    BuildContext context,
    BannerState state,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;

    if (state is BannerLoading) {
      // Display shimmer loading effect
      return const BannerShimmerList();
    }

    if (state is BannersLoaded) {
      // Display list of banners
      return _buildBannersList(context, state.banners, l10n);
    }

    if (state is BannerOperationLoading) {
      // Display list of banners during operation
      return _buildBannersList(context, state.currentBanners, l10n);
    }

    if (state is BannerError) {
      // Display error message
      return _buildErrorContent(context, state, l10n);
    }

    // Display empty state
    return _buildEmptyContent(context, l10n);
  }

  /// Builds a grid view of banner cards.
  Widget _buildBannersList(
    BuildContext context,
    List<BannerEntity> banners,
    AppLocalizations l10n,
  ) {
    if (banners.isEmpty) {
      // Display empty state if no banners
      return _buildEmptyContent(context, l10n);
    }

    // Display banners in a 2-column grid
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // Two cards per row
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 1.4, // Adjust for better banner card proportions
      ),
      itemCount: banners.length,
      itemBuilder: (context, index) {
        final banner = banners[index];
        return BannerCard(
          banner: banner,
          onEdit: () {
            // Navigate to edit screen for the selected banner
            context.go('/admin/banners/edit/${banner.id}');
          },
          onDelete: () {
            // Show delete confirmation dialog
            _showDeleteConfirmation(context, banner, l10n);
          },
        );
      },
    );
  }

  /// Builds the error content displayed when banner loading fails.
  Widget _buildErrorContent(
    BuildContext context,
    BannerError state,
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
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withOpacity(0.15)
                : Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 80.sp, color: colors.error),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoadBanners,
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
                // Retry loading banners
                context.read<BannerBloc>().add(const LoadBannersEvent());
                context.read<AdminDataBloc>().add(RefreshBannersDataEvent());
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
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

  /// Builds the empty content displayed when no banners are available.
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
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withOpacity(0.15)
                : Colors.grey.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.view_carousel_rounded,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noBannersFound,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.createYourFirstBanner ??
                  'Create your first banner to showcase promotions',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => context.go('/admin/banners/add'),
              icon: Icon(Icons.add_rounded, size: 18.sp),
              label: Text(l10n.addYourFirstBanner),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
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

  /// Builds the floating action button for adding new banners.
  Widget _buildFloatingActionButton(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/admin/banners/add'),
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  l10n.addBanner,
                  style: AppTextStyles.button.copyWith(
                    color: Colors.white,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Displays a confirmation dialog for deleting a banner.
  void _showDeleteConfirmation(
    BuildContext context,
    BannerEntity banner,
    AppLocalizations l10n,
  ) {
    final colors = context.colors;

    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(180),
      builder: (context) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Row(
          children: [
            Icon(Icons.warning_rounded, color: colors.error, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              l10n.deleteBanner,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          l10n.confirmDeleteBanner ??
              'Are you sure you want to delete "${banner.titleEn}"?',
          style: AppTextStyles.bodyMedium.copyWith(color: colors.textSecondary),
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
              // Trigger banner deletion
              context.read<BannerBloc>().add(DeleteBannerEvent(id: banner.id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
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
