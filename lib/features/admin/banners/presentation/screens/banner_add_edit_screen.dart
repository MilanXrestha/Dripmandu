import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/banner_entity.dart';
import '../bloc/banner_bloc.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/banner_event.dart';
import '../bloc/banner_state.dart';
import '../widgets/banner_form.dart';
import '../widgets/banner_form_shimmer.dart';

/// Screen for creating or editing a banner with form validation and state management.
class BannerAddEditScreen extends StatefulWidget {
  final String? id;

  const BannerAddEditScreen({super.key, this.id});

  @override
  State<BannerAddEditScreen> createState() => _BannerAddEditScreenState();
}

class _BannerAddEditScreenState extends State<BannerAddEditScreen>
    with TickerProviderStateMixin {
  BannerEntity? _banner;
  bool _isLoading = false;
  bool _isSavingBanner = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize entrance animations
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

    // Load banner data if editing
    if (widget.id != null && widget.id!.isNotEmpty) {
      final adminDataState = context.read<AdminDataBloc>().state;

      // Try to find banner in global state first
      BannerEntity? existingBanner;
      try {
        existingBanner = adminDataState.banners.firstWhere(
          (banner) => banner.id == widget.id,
        );
      } catch (_) {
        existingBanner = null;
      }

      if (existingBanner != null) {
        // Use cached banner from global state
        setState(() {
          _banner = existingBanner;
        });
      } else {
        // Fetch from API if not in cache
        setState(() {
          _isLoading = true;
        });
        context.read<BannerBloc>().add(GetBannerEvent(id: widget.id!));
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.id != null && widget.id!.isNotEmpty;

    return Stack(
      children: [
        Scaffold(
          backgroundColor: colors.background,
          body: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: Transform.translate(
                  offset: Offset(0, _slideAnimation.value),
                  child: BlocConsumer<BannerBloc, BannerState>(
                    listener: (context, state) {
                      // Handle banner loaded state
                      if (state is BannerLoaded) {
                        setState(() {
                          _banner = state.banner;
                          _isLoading = false;
                          _isSavingBanner = false;
                        });
                      }
                      // Handle loading state
                      else if (state is BannerLoading) {
                        setState(() {
                          _isLoading = true;
                          _isSavingBanner = false;
                        });
                      }
                      // Handle operation loading state
                      else if (state is BannerOperationLoading) {
                        setState(() {
                          _isLoading = false;
                          _isSavingBanner = true;
                        });
                      }
                      // Handle successful operation
                      else if (state is BannerOperationSuccess) {
                        setState(() {
                          _isLoading = false;
                          _isSavingBanner = false;
                        });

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

                        // Refresh global state before navigation
                        context.read<AdminDataBloc>().add(
                          RefreshBannersDataEvent(),
                        );

                        // Navigate back after state update
                        Future.delayed(const Duration(milliseconds: 500), () {
                          if (mounted) {
                            context.go('/admin/banners');
                          }
                        });
                      }
                      // Handle error state
                      else if (state is BannerError) {
                        setState(() {
                          _isLoading = false;
                          _isSavingBanner = false;
                        });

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
                            _buildHeaderSection(context, l10n, isEdit),
                            SizedBox(height: 32.h),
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

        // Full-screen loading overlay during save operations
        if (_isSavingBanner) _buildSavingOverlay(context),
      ],
    );
  }

  /// Builds the loading overlay displayed during save operations.
  Widget _buildSavingOverlay(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.id != null;
    final l10n = AppLocalizations.of(context)!;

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
                isEdit ? l10n.updatingProduct : l10n.creatingProduct,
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
                  isEdit ? l10n.editBanner : l10n.addBanner,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isEdit ? l10n.updateProductDesc : l10n.createProductDesc,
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
                  color: colors.primary.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: InkWell(
              onTap: _isSavingBanner
                  ? null
                  : () => context.go('/admin/banners'),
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
                    l10n.back,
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

  /// Builds the form content with shimmer loading or actual form.
  Widget _buildFormContent(
    BuildContext context,
    BannerState state,
    AppLocalizations l10n,
    bool isEdit,
  ) {
    // Show shimmer while loading
    if (_isLoading || (state is BannerLoading && _banner == null)) {
      return const BannerFormShimmer();
    }

    return BannerForm(
      banner: _banner,
      isEdit: isEdit,
      isSubmitting: _isSavingBanner,
      onSubmit: (updatedBanner) {
        if (isEdit) {
          // Ensure banner has correct ID when updating
          final bannerWithId = updatedBanner.copyWith(id: widget.id);
          context.read<BannerBloc>().add(
            UpdateBannerEvent(banner: bannerWithId),
          );
        } else {
          // Create new banner
          context.read<BannerBloc>().add(AddBannerEvent(banner: updatedBanner));
        }
      },
      onCancel: () {
        if (!_isSavingBanner) {
          context.go('/admin/banners');
        }
      },
    );
  }
}
