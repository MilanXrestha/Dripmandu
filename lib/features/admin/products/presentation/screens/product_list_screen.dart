import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/storage/local/hive_manager.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/number_format_utils.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/product_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_shimmer.dart';
import '../../../categories/presentation/widgets/search_box.dart';

/// Screen for listing and managing all products in the admin panel.
///
/// Supports filtering by: top-rated, featured, low-stock, new-arrival
class ProductListScreen extends StatefulWidget {
  final String? filter;

  const ProductListScreen({Key? key, this.filter}) : super(key: key);

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;

  Timer? _searchDebounceTimer;
  static const Duration _searchDebounceTime = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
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

    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeProducts();
    });
  }

  @override
  void didUpdateWidget(ProductListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Detect filter parameter changes
    if (oldWidget.filter != widget.filter) {
      // Clear search input when filter changes
      _searchController.clear();

      // Apply new filter or clear if null
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (widget.filter == null || widget.filter!.isEmpty) {
          // Filter was removed, show all products
          context.read<ProductBloc>().add(ClearSearchEvent());
        } else {
          // New filter applied
          _applyFilter();
        }
      });
    }
  }

  /// Initialize products and apply filter if specified
  void _initializeProducts() async {
    final adminDataState = context.read<AdminDataBloc>().state;
    final productState = context.read<ProductBloc>().state;

    // Check for corrupted data
    bool hasCorruptedData = false;
    if (adminDataState.products.isNotEmpty) {
      hasCorruptedData = adminDataState.products.any((prod) =>
      (prod.nameEn.isEmpty && prod.nameNp.isEmpty) ||
          prod.id.isEmpty ||
          prod.images.isEmpty ||
          (prod.nameEn.isNotEmpty && prod.nameNp.isEmpty));
    }

    if (hasCorruptedData) {
      await HiveManager.clearBox(HiveManager.productsBoxName);
      context.read<ProductBloc>().add(RefreshProductsEvent());
      context.read<AdminDataBloc>().add(RefreshProductsDataEvent());
      return;
    }

    // Set products from AdminDataBloc if available
    if (adminDataState.products.isNotEmpty && productState is! ProductsLoaded) {
      context.read<ProductBloc>().add(
        SetProductsEvent(adminDataState.products),
      );

      // Apply filter after setting products
      if (widget.filter != null && widget.filter!.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _applyFilter();
        });
      }
    } else if (adminDataState.products.isEmpty && productState is ProductInitial) {
      context.read<ProductBloc>().add(LoadProductsEvent());
    } else if (productState is ProductInitial &&
        adminDataState.products.isNotEmpty) {
      context.read<ProductBloc>().add(
        SetProductsEvent(adminDataState.products),
      );

      // Apply filter after setting products
      if (widget.filter != null && widget.filter!.isNotEmpty) {
        Future.delayed(const Duration(milliseconds: 100), () {
          _applyFilter();
        });
      }
    } else if (productState is ProductsLoaded) {
      // Products already loaded, just apply filter if needed
      if (widget.filter != null && widget.filter!.isNotEmpty) {
        _applyFilter();
      } else {
        // No filter, ensure we show all products
        context.read<ProductBloc>().add(ClearSearchEvent());
      }
    }
  }

  /// Apply the filter based on the query parameter
  void _applyFilter() {
    if (widget.filter == null || widget.filter!.isEmpty) {
      // No filter, clear any existing search/filter
      context.read<ProductBloc>().add(ClearSearchEvent());
      return;
    }

    // Apply the filter using the special search event
    context.read<ProductBloc>().add(
      SearchProductsEvent(query: '__FILTER__${widget.filter}'),
    );
  }

  /// Get display label for the filter
  String _getFilterLabel(String filter) {
    final l10n = AppLocalizations.of(context)!;
    switch (filter) {
      case 'top-rated':
        return l10n.topRatedProducts ?? 'Top Rated Products';
      case 'featured':
        return l10n.featuredProducts ?? 'Featured Products';
      case 'low-stock':
        return l10n.lowStockProducts ?? 'Low Stock Products';
      case 'new-arrival':
        return l10n.newArrivals ?? 'New Arrivals';
      default:
        return '';
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounceTime, () {
      context.read<ProductBloc>().add(SearchProductsEvent(query: query));
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _searchDebounceTimer?.cancel();

    // If we have a filter, reapply it, otherwise show all
    if (widget.filter != null && widget.filter!.isNotEmpty) {
      _applyFilter();
    } else {
      context.read<ProductBloc>().add(ClearSearchEvent());
    }
  }

  /// Clear the filter and show all products
  void _clearFilter() {
    // Navigate without filter parameter
    context.go('/admin/products');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return GestureDetector(
      onTap: () {
        if (_searchFocusNode.hasFocus) {
          _searchFocusNode.unfocus();
        }
      },
      child: BlocListener<AdminDataBloc, AdminDataState>(
        listenWhen: (previous, current) => previous.products != current.products,
        listener: (context, adminState) {
          if (adminState.products.isNotEmpty) {
            final productState = context.read<ProductBloc>().state;
            if (productState is! ProductsLoaded ||
                (productState as ProductsLoaded).products.length !=
                    adminState.products.length) {
              context.read<ProductBloc>().add(
                SetProductsEvent(adminState.products),
              );

              // Reapply filter if active, otherwise show all
              Future.delayed(const Duration(milliseconds: 100), () {
                if (widget.filter != null && widget.filter!.isNotEmpty) {
                  _applyFilter();
                } else {
                  context.read<ProductBloc>().add(ClearSearchEvent());
                }
              });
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
                  child: BlocConsumer<ProductBloc, ProductState>(
                    listener: (context, state) {
                      if (state is ProductOperationSuccess) {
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
                      } else if (state is ProductError) {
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
                      return RefreshIndicator(
                        onRefresh: () async {
                          _searchController.clear();
                          await HiveManager.clearBox(HiveManager.productsBoxName);
                          context.read<ProductBloc>().add(RefreshProductsEvent());
                          context
                              .read<AdminDataBloc>()
                              .add(RefreshProductsDataEvent());
                          await Future.delayed(const Duration(milliseconds: 1500));

                          // Reapply filter after refresh
                          if (widget.filter != null && widget.filter!.isNotEmpty) {
                            _applyFilter();
                          }
                        },
                        color: colors.primary,
                        child: SingleChildScrollView(
                          padding: EdgeInsets.all(24.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeaderSection(context, l10n, state),
                              SizedBox(height: 24.h),

                              // Show filter chip if active
                              if (widget.filter != null && widget.filter!.isNotEmpty)
                                _buildFilterChip(context, l10n),

                              if (widget.filter != null && widget.filter!.isNotEmpty)
                                SizedBox(height: 16.h),

                              _buildSearchSection(context, state, l10n),
                              SizedBox(height: 32.h),
                              _buildContent(
                                  context, state, l10n, isDarkMode, colors.primary),
                              SizedBox(height: 100.h),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
          floatingActionButton: _buildFloatingActionButton(context, l10n),
        ),
      ),
    );
  }

  /// Build filter chip showing active filter with option to clear
  Widget _buildFilterChip(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.primary.withAlpha(76),
          width: 1.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.filter_list_rounded,
            size: 20.sp,
            color: colors.primary,
          ),
          SizedBox(width: 8.w),
          Text(
            '${l10n.filterLabel ?? "Filter"}: ${_getFilterLabel(widget.filter!)}',
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: 12.w),
          InkWell(
            onTap: _clearFilter,
            borderRadius: BorderRadius.circular(20.r),
            child: Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: colors.primary.withAlpha(51),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                size: 16.sp,
                color: colors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderSection(
      BuildContext context, AppLocalizations l10n, ProductState state) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).languageCode;

    return Container(
      padding: EdgeInsets.all(28.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(25),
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
                  widget.filter != null && widget.filter!.isNotEmpty
                      ? _getFilterLabel(widget.filter!)
                      : l10n.products,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _getSubtitle(state, l10n),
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
                  Icons.inventory_2_outlined,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  _getProductCount(state, locale),
                  style: AppTextStyles.buttonLarge.copyWith(
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection(
      BuildContext context, ProductState state, AppLocalizations l10n) {
    return SearchBox(
      controller: _searchController,
      focusNode: _searchFocusNode,
      hintText: l10n.searchProducts,
      onChanged: _onSearchChanged,
      onClear: _clearSearch,
      isSearching: false,
      resultCount: state is ProductsLoaded ? state.filteredProducts.length : 0,
      totalCount: state is ProductsLoaded ? state.products.length : 0,
    );
  }

  Widget _buildFloatingActionButton(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withAlpha(102),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/admin/products/add'),
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 20.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  l10n.addProduct,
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

  String _getSubtitle(ProductState state, AppLocalizations l10n) {
    if (state is ProductLoading && state.operation == ProductOperation.none) {
      return l10n.loadingProducts;
    } else if (state is ProductsLoaded) {
      if (widget.filter != null && widget.filter!.isNotEmpty) {
        return l10n.showingFilteredProducts ?? 'Showing filtered products';
      }
      if (state.searchQuery.isNotEmpty && !state.searchQuery.startsWith('__FILTER__')) {
        return l10n.searchResultsFor(state.searchQuery);
      }
      return l10n.manageProductInventory;
    } else if (state is ProductError) {
      return l10n.failedToLoadProducts;
    } else {
      return l10n.manageProductInventory;
    }
  }

  String _getProductCount(ProductState state, String locale) {
    if (state is ProductLoading && state.operation == ProductOperation.none) {
      return '...';
    } else if (state is ProductsLoaded) {
      if (widget.filter != null && widget.filter!.isNotEmpty) {
        return '${NumberFormatUtils.formatNumber(state.filteredProducts.length, locale)}/${NumberFormatUtils.formatNumber(state.products.length, locale)}';
      }
      if (state.searchQuery.isNotEmpty && !state.searchQuery.startsWith('__FILTER__')) {
        return '${NumberFormatUtils.formatNumber(state.filteredProducts.length, locale)}/${NumberFormatUtils.formatNumber(state.products.length, locale)}';
      }
      return NumberFormatUtils.formatNumber(state.products.length, locale);
    } else if (state is ProductLoading && state.products != null) {
      return NumberFormatUtils.formatNumber(state.products!.length, locale);
    } else {
      return NumberFormatUtils.formatNumber(0, locale);
    }
  }

  Widget _buildContent(
      BuildContext context,
      ProductState state,
      AppLocalizations l10n,
      bool isDarkMode,
      Color primaryColor,
      ) {
    if (state is ProductLoading &&
        state.operation == ProductOperation.none &&
        state.products == null) {
      return ProductShimmerGrid(
        crossAxisCount: _getCrossAxisCount(context),
        itemCount: 8,
      );
    } else if (state is ProductLoading && state.products != null) {
      final productsToShow = state.products!;
      return _buildProductsList(context, productsToShow, l10n);
    } else if (state is ProductsLoaded) {
      final productsToShow = state.filteredProducts;

      if (productsToShow.isEmpty) {
        if (widget.filter != null && widget.filter!.isNotEmpty) {
          return _buildNoFilterResults(context, l10n, widget.filter!);
        }
        if (state.searchQuery.isNotEmpty && !state.searchQuery.startsWith('__FILTER__')) {
          return _buildNoSearchResults(context, l10n, state.searchQuery);
        }
        return _buildEmptyContent(context, l10n);
      }

      return _buildProductsList(context, productsToShow, l10n);
    } else if (state is ProductError) {
      return _buildErrorContent(context, state, l10n);
    } else {
      return _buildEmptyContent(context, l10n);
    }
  }

  Widget _buildProductsList(
      BuildContext context,
      List<ProductEntity> products,
      AppLocalizations l10n,
      ) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _getCrossAxisCount(context),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 0.8,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductCard(
          product: product,
          onEdit: () => context.go('/admin/products/edit/${product.id}'),
          onDelete: () => _showDeleteConfirmation(context, product, l10n),
        );
      },
    );
  }

  /// Build no results UI when filter returns empty
  Widget _buildNoFilterResults(
      BuildContext context, AppLocalizations l10n, String filter) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.filter_list_off_rounded,
              size: 80.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noFilterResults ?? 'No Products Found',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              '${l10n.noProductsMatch ?? "No products match"} ${_getFilterLabel(filter)}',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: _clearFilter,
              icon: Icon(Icons.clear_rounded, size: 18.sp),
              label: Text(l10n.clearFilter ?? 'Clear Filter'),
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

  Widget _buildNoSearchResults(
      BuildContext context, AppLocalizations l10n, String query) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 80.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noSearchResults,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.noProductsMatchQuery(query),
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: _clearSearch,
              icon: Icon(Icons.clear_rounded, size: 18.sp),
              label: Text(l10n.clearSearch),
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

  Widget _buildErrorContent(
      BuildContext context, ProductError state, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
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
              l10n.failedToLoadProducts,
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
              onPressed: () async {
                await HiveManager.clearBox(HiveManager.productsBoxName);
                context.read<ProductBloc>().add(LoadProductsEvent());
                context.read<AdminDataBloc>().add(RefreshProductsDataEvent());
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

  Widget _buildEmptyContent(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Container(
        padding: EdgeInsets.all(32.w),
        decoration: BoxDecoration(
          color: isDarkMode ? colors.surface : colors.surface,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            if (!isDarkMode)
              BoxShadow(
                color: Colors.black.withAlpha(20),
                blurRadius: 15,
                spreadRadius: 0,
                offset: const Offset(0, 5),
              ),
          ],
          border: Border.all(
            color: isDarkMode
                ? colors.primary.withAlpha(38)
                : Colors.grey.withAlpha(25),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noProducts,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.createYourFirstProduct,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => context.go('/admin/products/add'),
              icon: Icon(Icons.add_rounded, size: 18.sp),
              label: Text(l10n.addYourFirstProduct),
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

  int _getCrossAxisCount(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width > 1400) {
      return 4;
    } else if (width > 1000) {
      return 3;
    } else if (width > 600) {
      return 2;
    } else {
      return 1;
    }
  }

  void _showDeleteConfirmation(
      BuildContext context, ProductEntity product, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(180),
      builder: (context) => AlertDialog(
        backgroundColor: isDarkMode ? colors.surface : colors.surface,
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
              l10n.deleteProduct,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          l10n.confirmDeleteProduct(
              product.nameEn.isNotEmpty ? product.nameEn : product.nameNp),
          style: AppTextStyles.bodyLarge.copyWith(
            color: colors.textSecondary,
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
              context.read<ProductBloc>().add(DeleteProductEvent(id: product.id));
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