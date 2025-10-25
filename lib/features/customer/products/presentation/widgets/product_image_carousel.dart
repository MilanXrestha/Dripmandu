import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../admin/products/domain/entities/product_entity.dart';

class ProductImageCarousel extends StatefulWidget {
  final ProductEntity product;

  const ProductImageCarousel({super.key, required this.product});

  @override
  State<ProductImageCarousel> createState() => _ProductImageCarouselState();
}

class _ProductImageCarouselState extends State<ProductImageCarousel> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final images = widget.product.images.isNotEmpty
        ? widget.product.images
        : [ProductImageEntity.empty()];

    return Container(
      color: isDarkMode ? colors.surface : Colors.grey[50],
      child: Column(
        children: [
          // Status bar spacing
          SizedBox(height: MediaQuery.of(context).padding.top + 60.h),

          // Main Image Viewer
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: images.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final image = images[index];
                return GestureDetector(
                  onTap: () {
                    _showImageGallery(context, images, index);
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    child: image.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: image.imageUrl,
                      fit: BoxFit.contain,
                      placeholder: (context, url) => Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.primary,
                          ),
                        ),
                      ),
                      errorWidget: (context, url, error) => Icon(
                        Icons.image_not_supported_outlined,
                        size: 64.r,
                        color: colors.textSecondary,
                      ),
                    )
                        : Icon(
                      Icons.image_not_supported_outlined,
                      size: 64.r,
                      color: colors.textSecondary,
                    ),
                  ),
                );
              },
            ),
          ),

          // Thumbnail Selector
          if (images.length > 1) ...[
            SizedBox(height: 16.h),
            SizedBox(
              height: 70.h,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                itemCount: images.length,
                itemBuilder: (context, index) {
                  final image = images[index];
                  final isSelected = _currentIndex == index;

                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      width: 60.w,
                      height: 60.w,
                      margin: EdgeInsets.only(right: 12.w),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: isSelected
                              ? colors.primary
                              : colors.textSecondary.withOpacity(0.2),
                          width: isSelected ? 2.5 : 1,
                        ),
                        boxShadow: isSelected
                            ? [
                          BoxShadow(
                            color: colors.primary.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                            : null,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10.r),
                        child: image.imageUrl.isNotEmpty
                            ? CachedNetworkImage(
                          imageUrl: image.imageUrl,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: colors.textSecondary.withOpacity(0.1),
                          ),
                          errorWidget: (context, url, error) => Icon(
                            Icons.image_not_supported_outlined,
                            size: 24.r,
                            color: colors.textSecondary,
                          ),
                        )
                            : Icon(
                          Icons.image_not_supported_outlined,
                          size: 24.r,
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: 16.h),
          ],
        ],
      ),
    );
  }

  void _showImageGallery(
      BuildContext context,
      List<ProductImageEntity> images,
      int initialIndex,
      ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        child: Stack(
          children: [
            PageView.builder(
              itemCount: images.length,
              controller: PageController(initialPage: initialIndex),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  child: Center(
                    child: CachedNetworkImage(
                      imageUrl: images[index].imageUrl,
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 16.h,
              right: 16.w,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.white, size: 32.r),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}