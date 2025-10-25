import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';
import '../../../profile/presentation/cubit/user_profile_cubit.dart';
import '../../../authentication/data/models/user_model.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_horizontal_list.dart';
import '../widgets/product_horizontal_list.dart';
import '../widgets/home_shimmer.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../generated/assets.gen.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../notification/presentation/widgets/notification_badge.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  String _getGreeting(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hour = DateTime.now().hour;

    if (hour < 12) return l10n.goodMorning;
    if (hour < 17) return l10n.goodAfternoon;
    return l10n.goodEvening;
  }

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) return '';
    return fullName.split(' ').first;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDarkMode
          ? SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      )
          : SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: BlocBuilder<CustomerDataBloc, CustomerDataState>(
          builder: (context, dataState) {
            // ========================================
            // LOADING STATE - Show shimmer
            // ========================================
            if (dataState.status == CustomerDataStatus.loading &&
                dataState.featuredProducts.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<CustomerDataBloc>().add(
                    const RefreshAllDataEvent(),
                  );
                  context.read<UserProfileCubit>().refreshUserProfile();
                  await Future.delayed(const Duration(milliseconds: 800));
                },
                child: const HomeScreenShimmer(),
              );
            }

            // ========================================
            // ERROR STATE - Show error (but not for auth errors)
            // ========================================
            final bool hasAuthError =
                dataState.errorMessage.toLowerCase().contains('not authorized') ||
                    dataState.errorMessage.toLowerCase().contains('no token') ||
                    dataState.errorMessage.toLowerCase().contains('authentication');

            if (dataState.status == CustomerDataStatus.error && !hasAuthError) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<CustomerDataBloc>().add(
                    const RefreshAllDataEvent(),
                  );
                  context.read<UserProfileCubit>().refreshUserProfile();
                  await Future.delayed(const Duration(milliseconds: 800));
                },
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(16.0),
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8.0),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade600,
                          size: 48,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.somethingWentWrong,
                          style: TextStyle(
                            color: Colors.red.shade800,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          dataState.errorMessage,
                          style: TextStyle(color: Colors.red.shade700),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () {
                            context.read<CustomerDataBloc>().add(
                              const RefreshAllDataEvent(),
                            );
                          },
                          icon: const Icon(Icons.refresh),
                          label: Text(l10n.tryAgain),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            // ========================================
            // SUCCESS STATE - Show content
            // ========================================
            return RefreshIndicator(
              onRefresh: () async {
                if (dataState.isRefreshing) return;

                context.read<CustomerDataBloc>().add(
                  const RefreshAllDataEvent(),
                );
                context.read<UserProfileCubit>().refreshUserProfile();

                await Future.delayed(const Duration(milliseconds: 800));
              },
              child: ClipRect(
                clipBehavior: Clip.none,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      // HEADER
                      BlocBuilder<UserProfileCubit, UserProfileState>(
                        builder: (context, userState) {
                          return _buildHeader(
                            context,
                            userState.user,
                            userState.status == UserProfileStatus.loading,
                          );
                        },
                      ),

                      // BANNER
                      Transform.translate(
                        offset: Offset(0, -30.h),
                        child: BannerCarousel(
                          banners: dataState.banners,
                          onBannerTapped: (bannerId, actionLink) {
                            
                          },
                        ),
                      ),

                      // CATEGORIES
                      Transform.translate(
                        offset: Offset(0, -5.h),
                        child: CategoryHorizontalList(
                          categories: dataState.categories,
                          onCategoryTapped: (categoryId, categoryName) {
                            
                          },
                          onSeeAllTapped: () {
                            
                          },
                        ),
                      ),

                      // FEATURED PRODUCTS
                      if (dataState.featuredProducts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 1.0),
                          child: ProductHorizontalList(
                            title: l10n.featuredProducts,
                            section: 'featured',
                            products: dataState.featuredProducts,
                            onProductTapped: (productId, productName, section) {
                              
                            },
                            onSeeAllTapped: (section) {
                              
                            },
                          ),
                        ),

                      // NEW ARRIVALS
                      if (dataState.newArrivals.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: ProductHorizontalList(
                            title: l10n.newArrivals,
                            section: 'new_arrival',
                            products: dataState.newArrivals,
                            onProductTapped: (productId, productName, section) {
                              
                            },
                            onSeeAllTapped: (section) {
                              
                            },
                          ),
                        ),

                      // TOP RATED
                      if (dataState.topRatedProducts.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: ProductHorizontalList(
                            title: l10n.topRatedProducts,
                            section: 'top_rated',
                            products: dataState.topRatedProducts,
                            onProductTapped: (productId, productName, section) {
                              
                            },
                            onSeeAllTapped: (section) {
                              
                            },
                          ),
                        ),

                      // BEST DEALS
                      if (dataState.bestDeals.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 20.0),
                          child: ProductHorizontalList(
                            title: l10n.bestDeals,
                            section: 'best_deal',
                            products: dataState.bestDeals,
                            onProductTapped: (productId, productName, section) {
                              
                            },
                            onSeeAllTapped: (section) {
                              
                            },
                          ),
                        ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context,
      UserModel? userProfile,
      bool isLoading,
      ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 16.w,
        right: 16.w,
        top: MediaQuery.of(context).padding.top + 8.h,
        bottom: 16.h,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // USER PROFILE PHOTO
          isLoading
              ? ShimmerCircle(size: 46.r)
              : GestureDetector(
            onTap: () => context.push('/profile'),
            child: Hero(
              tag: 'profile_picture',
              child: Container(
                width: 46.r,
                height: 46.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.04),
                  border: Border.all(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.12)
                        : Colors.black.withOpacity(0.08),
                    width: 1.5,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(46.r),
                  child: userProfile?.photoUrl?.isNotEmpty == true
                      ? CachedNetworkImage(
                    imageUrl: userProfile!.photoUrl!,
                    fit: BoxFit.cover,
                    fadeInDuration: const Duration(milliseconds: 150),
                    errorWidget: (context, url, error) => Icon(
                      Icons.person,
                      size: 24.r,
                      color: context.colors.primary,
                    ),
                  )
                      : Icon(
                    Icons.person,
                    size: 24.r,
                    color: context.colors.primary,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 12.w),

          // USER NAME & GREETING
          Expanded(
            child: isLoading
                ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                ShimmerBox(height: 18.h, width: 150.w),
                SizedBox(height: 5.h),
                ShimmerBox(height: 13.h, width: 100.w),
              ],
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  userProfile != null
                      ? '${l10n.hi}, ${_getFirstName(userProfile.fullName)}!'
                      : l10n.welcome,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                    fontSize: 17.sp,
                    letterSpacing: -0.3,
                    height: 1.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  _getGreeting(context),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.colors.textSecondary,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w400,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),

          // SEARCH ICON
          GestureDetector(
            onTap: () => context.push('/search'),
            child: Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.08)
                      : Colors.black.withOpacity(0.06),
                  width: 1,
                ),
              ),
              child: Center(
                child: SvgPicture.asset(
                  Assets.icons.svg.icSearch.path,
                  width: 20.r,
                  height: 20.r,
                  colorFilter: ColorFilter.mode(
                    context.colors.textPrimary,
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),

          SizedBox(width: 8.w),

          // NOTIFICATION
          NotificationBadge(
            onTap: () => context.push('/profile/notifications'),
          ),
        ],
      ),
    );
  }
}