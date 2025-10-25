import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/banners/domain/entities/banner_entity.dart';

class BannerCarousel extends StatefulWidget {
  final List<BannerEntity> banners;
  final Function(String bannerId, String actionLink)? onBannerTapped;

  const BannerCarousel({
    super.key,
    required this.banners,
    this.onBannerTapped,
  });

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  int _currentIndex = 0;
  final CarouselSliderController _carouselController = CarouselSliderController();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final List<List<Color>> gradientPresets = isDarkMode
        ? [
      [Color(0xFF334155), Color(0xFF64748B)], // Deep Slate Glow
      // [Color(0xFF1F2937), Color(0xFF4B5563)], // Charcoal Mist
      [Color(0xFF2C2C54), Color(0xFF4B3869)], // Dark Purple Steel
      [Color(0xFF232526), Color(0xFF414345)], // Carbon Steel (neutral, masculine)
    ]
        : [
      [Color(0xFF141E30), Color(0xFF243B55)], // Deep Space
      [Color(0xFF000000), Color(0xFF434343)], // Jet Black Fade
      [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)], // Deep Teal
    ];

    final validBanners = widget.banners
        .where((banner) =>
    banner.isActive &&
        banner.imageUrl.isNotEmpty &&
        (banner.titleEn.isNotEmpty || banner.titleNp.isNotEmpty))
        .toList();

    if (validBanners.isEmpty) {
      return SizedBox(
        height: 170.h,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_not_supported_outlined,
                size: 48.r,
                color: Colors.grey.shade400,
              ),
              SizedBox(height: 8.h),
              Text(
                AppLocalizations.of(context)!.noBannersAvailable,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        // Banner carousel
        SizedBox(
          height: 200.h,
          child: CarouselSlider.builder(
            key: ValueKey('carousel_$isDarkMode'), // ← ADD THIS KEY
            carouselController: _carouselController,
            itemCount: validBanners.length,
            itemBuilder: (context, index, realIndex) {
              final banner = validBanners[index];
              final gradientIndex = index % gradientPresets.length;
              return _buildBannerCard(
                context,
                banner,
                gradientPresets[gradientIndex],
                isDarkMode, // ← PASS isDarkMode
              );
            },
            options: CarouselOptions(
              height: 200.h,
              viewportFraction: 0.90,
              autoPlay: validBanners.length > 1,
              autoPlayInterval: const Duration(seconds: 5),
              autoPlayAnimationDuration: const Duration(milliseconds: 1000),
              autoPlayCurve: Curves.easeInOutCubic,
              enlargeCenterPage: true,
              enlargeFactor: 0.10,
              enableInfiniteScroll: validBanners.length > 1,
              onPageChanged: (index, reason) {
                setState(() {
                  _currentIndex = index;
                });
              },
            ),
          ),
        ),

        // Indicator dots - BLACK in light mode, WHITE in dark mode
        if (validBanners.length > 1) ...[
          SizedBox(height: 12.h),
          AnimatedSmoothIndicator(
            activeIndex: _currentIndex,
            count: validBanners.length,
            effect: ExpandingDotsEffect(
              dotHeight: 7.h,
              dotWidth: 7.w,
              activeDotColor: isDarkMode ? Colors.white : Colors.black,
              dotColor: isDarkMode
                  ? Colors.white.withOpacity(0.3)
                  : Colors.black.withOpacity(0.3),
              expansionFactor: 3.5,
              spacing: 8.w,
            ),
            onDotClicked: (index) {
              _carouselController.animateToPage(index);
            },
          ),
        ],
      ],
    );
  }

  Widget _buildBannerCard(
      BuildContext context,
      BannerEntity banner,
      List<Color> gradientColors,
      bool isDarkMode, // ← RECEIVE isDarkMode
      ) {
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';
    final l10n = AppLocalizations.of(context)!;

    final title = isNepali ? banner.titleNp : banner.titleEn;
    final subtitle = isNepali ? banner.subtitleNp : banner.subtitleEn;

    final effectiveGradient = isDarkMode
        ? gradientColors.map((c) => Color.lerp(c, Colors.black, 0.4)!).toList()
        : gradientColors;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 6.w),
      height: 300.h,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.bottomCenter,
        children: [
          // MAIN BANNER CARD
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: 160.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.r),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: effectiveGradient,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24.r),
                child: Stack(
                  children: [
                    // Decorative circle
                    Positioned(
                      top: -40.h,
                      right: 40.w,
                      child: Container(
                        width: 150.w,
                        height: 150.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.08),
                        ),
                      ),
                    ),

                    // TEXT CONTENT
                    Positioned(
                      left: 20.w,
                      top: 0,
                      bottom: 0,
                      child: SizedBox(
                        width: 0.42.sw,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (subtitle.isNotEmpty) ...[
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 10.w,
                                  vertical: 4.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(16.r),
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.5),
                                    width: 1.5,
                                  ),
                                ),
                                child: Text(
                                  subtitle.toUpperCase(),
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    fontSize: 8.sp,
                                  ),
                                ),
                              ),
                              SizedBox(height: 8.h),
                            ],

                            Text(
                              title,
                              style: AppTextStyles.h4.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                height: 1.1,
                                fontSize: 18.sp,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),

                            SizedBox(height: 12.h),

                            if (banner.actionLink.isNotEmpty)
                              _buildShopNowButton(context, banner, l10n.shopNow),
                          ],
                        ),
                      ),
                    ),

                    // Tap overlay
                    Positioned.fill(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => _handleBannerTap(context, banner),
                          borderRadius: BorderRadius.circular(24.r),
                          splashColor: Colors.white.withOpacity(0.1),
                          highlightColor: Colors.white.withOpacity(0.05),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // PRODUCT IMAGE - EXTENDS ABOVE THE CARD
          Positioned(
            right: -10.w,
            bottom: -30.w,
            child: Hero(
              tag: 'banner_product_${banner.id}',
              child: SizedBox(
                width: 200.w,
                height: 220.h,
                child: CachedNetworkImage(
                  imageUrl: banner.imageUrl,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomCenter,
                  fadeInDuration: const Duration(milliseconds: 200),
                  httpHeaders: const {
                    'Accept': 'image/webp,image/apng,image/png,image/*,*/*;q=0.8',
                    'Cache-Control': 'max-age=86400',
                  },
                  errorWidget: (context, url, error) => Container(
                    alignment: Alignment.bottomCenter,
                    padding: EdgeInsets.only(bottom: 50.h),
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white.withOpacity(0.4),
                      size: 50.r,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShopNowButton(
      BuildContext context,
      BannerEntity banner,
      String buttonText,
      ) {
    return Container(
      height: 36.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: ElevatedButton(
        onPressed: () => _handleBannerTap(context, banner),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          elevation: 0,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              buttonText,
              style: AppTextStyles.buttonSmall.copyWith(
                color: Colors.black87,
                fontWeight: FontWeight.w800,
                fontSize: 11.sp,
                letterSpacing: 0.2,
              ),
            ),
            SizedBox(width: 5.w),
            Container(
              padding: EdgeInsets.all(2.5.r),
              decoration: BoxDecoration(
                color: Colors.black87,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_forward_rounded,
                size: 10.r,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleBannerTap(BuildContext context, BannerEntity banner) {
    widget.onBannerTapped?.call(banner.id, banner.actionLink);

    if (banner.actionLink.isNotEmpty) {
      _navigateFromActionLink(context, banner.actionLink);
    }
  }

  void _navigateFromActionLink(BuildContext context, String actionLink) {
    try {
      final cleanLink = actionLink.trim();

      if (cleanLink.startsWith('/')) {
        context.push(cleanLink);
      } else if (cleanLink.startsWith('http://') ||
          cleanLink.startsWith('https://')) {
        
      } else {
        context.push('/product/$cleanLink');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open link: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}