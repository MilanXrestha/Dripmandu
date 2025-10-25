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
import '../../domain/entities/category_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/category_bloc.dart';
import '../bloc/category_event.dart';
import '../bloc/category_state.dart';
import '../widgets/category_card.dart';
import '../widgets/category_shimmer.dart';
import '../widgets/search_box.dart';

/// Screen for managing categories, supporting search, refresh, and CRUD operations.
/// It includes pull-to-refresh functionality, debounced real-time search, a responsive grid layout,
/// and handles loading, error states, and data recovery mechanisms.
class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen>
    with TickerProviderStateMixin {
  /// Controller for managing entry animations
  late AnimationController _animationController;

  /// Fade-in animation for smooth screen entry
  late Animation<double> _fadeAnimation;

  /// Slide animation for vertical entry effect
  late Animation<double> _slideAnimation;

  /// Controller for the search input field
  late TextEditingController _searchController;

  /// Focus node to manage search field focus state
  late FocusNode _searchFocusNode;

  /// Timer to debounce search input and prevent excessive API calls
  Timer? _searchDebounceTimer;

  /// Duration to wait before executing search after user stops typing
  static const Duration _searchDebounceTime = Duration(milliseconds: 300);

  @override
  void initState() {
    super.initState();

    // Initialize animation controller with 1 second duration
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    // Configure fade animation from transparent to opaque
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    // Configure slide animation from 30px down to original position
    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic),
      ),
    );

    // Initialize search controllers
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();

    // Start entry animations
    _animationController.forward();

    // Initialize categories after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeCategories();
    });
  }

  /// Initializes categories from the AdminDataBloc or loads them from the API.
  ///
  /// It checks for corrupted data (empty category names), clears cache and forces a refresh if corruption is detected,
  /// syncs categories between AdminDataBloc and CategoryBloc, and loads from the API if no categories are found in either bloc.

  void _initializeCategories() async {
    final adminDataState = context.read<AdminDataBloc>().state;
    final categoryState = context.read<CategoryBloc>().state;

    // Check for corrupted data (categories with empty names in both languages)
    bool hasCorruptedData = false;
    if (adminDataState.categories.isNotEmpty) {
      hasCorruptedData = adminDataState.categories.any(
        (cat) => cat.nameEn.isEmpty && cat.nameNp.isEmpty,
      );
    }

    if (hasCorruptedData) {
      // Clear corrupted cache and force fresh data from API
      await HiveManager.clearBox(HiveManager.categoriesBoxName);
      context.read<CategoryBloc>().add(RefreshCategoriesEvent());
      context.read<AdminDataBloc>().add(RefreshCategoriesDataEvent());
    } else if (adminDataState.categories.isNotEmpty &&
        categoryState is! CategoriesLoaded) {
      // Sync categories from AdminDataBloc to CategoryBloc
      context.read<CategoryBloc>().add(
        SetCategoriesEvent(adminDataState.categories),
      );
    } else if (adminDataState.categories.isEmpty &&
        categoryState is CategoryInitial) {
      // No categories in either bloc, load from API
      context.read<CategoryBloc>().add(LoadCategoriesEvent());
    } else if (categoryState is CategoryInitial &&
        adminDataState.categories.isNotEmpty) {
      // CategoryBloc is in initial state but AdminDataBloc has data
      context.read<CategoryBloc>().add(
        SetCategoriesEvent(adminDataState.categories),
      );
    }
  }

  @override
  void dispose() {
    // Clean up controllers and timers to prevent memory leaks
    _animationController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _searchDebounceTimer?.cancel();
    super.dispose();
  }

  /// Handles search input with debounce to prevent excessive API calls.
  ///
  /// The search is triggered only after the user stops typing for the
  /// duration specified in [_searchDebounceTime].
  void _onSearchChanged(String query) {
    // Cancel previous timer if user is still typing
    _searchDebounceTimer?.cancel();

    // Start new timer - will execute search only if not cancelled
    _searchDebounceTimer = Timer(_searchDebounceTime, () {
      context.read<CategoryBloc>().add(SearchCategoriesEvent(query: query));
    });
  }

  /// Clears the search input and shows all categories.
  ///
  /// Also dismisses the keyboard and cancels any pending debounced search.
  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _searchDebounceTimer?.cancel();
    context.read<CategoryBloc>().add(ClearSearchEvent());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

    return GestureDetector(
      // Dismiss keyboard when tapping outside search box
      onTap: () {
        if (_searchFocusNode.hasFocus) {
          _searchFocusNode.unfocus();
        }
      },
      child: BlocListener<AdminDataBloc, AdminDataState>(
        // Listen for category changes in the AdminDataBloc and sync with CategoryBloc
        listenWhen: (previous, current) =>
            previous.categories != current.categories,
        listener: (context, adminState) {
          if (adminState.categories.isNotEmpty) {
            // Update CategoryBloc only if it doesn't have categories or has different count
            final categoryState = context.read<CategoryBloc>().state;
            if (categoryState is! CategoriesLoaded ||
                (categoryState).categories.length !=
                    adminState.categories.length) {
              context.read<CategoryBloc>().add(
                SetCategoriesEvent(adminState.categories),
              );
            }
          }
        },
        child: Stack(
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
                          // Handle successful CRUD operations
                          if (state is CategoryOperationSuccess) {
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
                          }
                          // Handle errors
                          else if (state is CategoryError) {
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
                              // Clear search and refresh data from API
                              _clearSearch();
                              context.read<CategoryBloc>().add(
                                RefreshCategoriesEvent(),
                              );
                              context.read<AdminDataBloc>().add(
                                RefreshCategoriesDataEvent(),
                              );

                              // Minimum display time for loading indicator
                              await Future.delayed(
                                const Duration(milliseconds: 1500),
                              );
                            },
                            color: colors.primary,
                            child: SingleChildScrollView(
                              padding: EdgeInsets.all(24.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildHeaderSection(context, l10n, state),
                                  SizedBox(height: 24.h),
                                  _buildSearchSection(context, state),
                                  SizedBox(height: 32.h),
                                  _buildContent(
                                    context,
                                    state,
                                    l10n,
                                    isDarkMode,
                                    colors.primary,
                                  ),
                                  SizedBox(height: 100.h),
                                  // Bottom padding for FAB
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

            // Loading overlay for CRUD operations (create, update, delete)
            BlocBuilder<CategoryBloc, CategoryState>(
              builder: (context, state) {
                // Show overlay only during CRUD operations, not initial load
                if (state is CategoryLoading &&
                    state.operation != CategoryOperation.none) {
                  // Determine message based on operation type
                  String message = '';
                  switch (state.operation) {
                    case CategoryOperation.create:
                      message = 'Creating category...';
                      break;
                    case CategoryOperation.update:
                      message = 'Updating category...';
                      break;
                    case CategoryOperation.delete:
                      message = 'Deleting category...';
                      break;
                    default:
                      message = 'Processing...';
                  }

                  return _buildLoadingOverlay(context, message);
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the loading overlay shown during CRUD operations.
  ///
  /// Displays a centered loading indicator with a message indicating
  /// the current operation (create, update, or delete).
  Widget _buildLoadingOverlay(BuildContext context, String message) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: Colors.black.withAlpha(128), // Semi-transparent backdrop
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
                color: Colors.black.withAlpha(51),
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

  /// Builds the header section with title and category count.
  ///
  /// Displays:
  /// - Page title
  /// - Subtitle (contextual based on state)
  /// - Category count badge
  Widget _buildHeaderSection(
    BuildContext context,
    AppLocalizations l10n,
    CategoryState state,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final colors = context.colors;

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
                // Main title
                Text(
                  l10n.categories,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                // Contextual subtitle
                Text(
                  _getSubtitle(state),
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Category count badge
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
                Icon(Icons.category_rounded, color: Colors.white, size: 18.sp),
                SizedBox(width: 8.w),
                Text(
                  _getCategoryCount(state),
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

  /// Builds the search box section.
  ///
  /// Provides real-time search functionality with result counts.
  Widget _buildSearchSection(BuildContext context, CategoryState state) {
    final l10n = AppLocalizations.of(context)!;
    return SearchBox(
      controller: _searchController,
      focusNode: _searchFocusNode,
      hintText: l10n.searchCategories,
      onChanged: _onSearchChanged,
      onClear: _clearSearch,
      isSearching: false,
      resultCount: state is CategoriesLoaded
          ? state.filteredCategories.length
          : 0,
      totalCount: state is CategoriesLoaded ? state.categories.length : 0,
    );
  }

  /// Builds the floating action button to add new categories.
  ///
  /// Navigates to the add category screen when tapped.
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
            color: colors.primary.withAlpha(102),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/admin/categories/add'),
          borderRadius: BorderRadius.circular(16.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14.h),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_rounded, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  l10n.addCategory,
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

  /// Gets the subtitle text based on current state.
  ///
  /// Returns contextual messages for:
  /// - Loading state
  /// - Search results
  /// - Normal management view
  /// - Error state
  String _getSubtitle(CategoryState state) {
    final l10n = AppLocalizations.of(context)!;

    if (state is CategoryLoading && state.operation == CategoryOperation.none) {
      return l10n.loadingCategories;
    } else if (state is CategoriesLoaded) {
      if (state.searchQuery.isNotEmpty) {
        return l10n.searchResultsFor(state.searchQuery);
      }
      return l10n.manageCategories;
    } else if (state is CategoryError) {
      return l10n.errorLoadingCategories;
    } else {
      return l10n.manageCategories;
    }
  }

  /// Gets the category count text based on current state.
  ///
  /// Returns:
  /// - "..." during loading
  /// - "X/Y" format during search (X results out of Y total)
  /// - "X" for normal view (total count)
  /// - "0" for empty or error states
  String _getCategoryCount(CategoryState state) {
    final currentLocale = Localizations.localeOf(context).languageCode;

    if (state is CategoryLoading && state.operation == CategoryOperation.none) {
      return '...';
    } else if (state is CategoriesLoaded) {
      // Show filtered/total format during search
      if (state.searchQuery.isNotEmpty) {
        return '${NumberFormatUtils.formatNumber(state.filteredCategories.length, currentLocale)}/${NumberFormatUtils.formatNumber(state.categories.length, currentLocale)}';
      }
      return NumberFormatUtils.formatNumber(
        state.categories.length,
        currentLocale,
      );
    } else if (state is CategoryLoading && state.categories != null) {
      // During CRUD operations, show current count
      return NumberFormatUtils.formatNumber(
        state.categories!.length,
        currentLocale,
      );
    } else {
      return NumberFormatUtils.formatNumber(0, currentLocale);
    }
  }

  /// Builds the main content section (category grid or empty/error state).
  ///
  /// Handles different states:
  /// - Loading: Shows shimmer placeholders
  /// - Loaded: Shows category grid
  /// - Empty: Shows empty state UI
  /// - Error: Shows error message with retry option
  /// - Search with no results: Shows no results message
  Widget _buildContent(
    BuildContext context,
    CategoryState state,
    AppLocalizations l10n,
    bool isDarkMode,
    Color primaryColor,
  ) {
    // Show shimmer loading only for initial load (no cached data)
    if (state is CategoryLoading &&
        state.operation == CategoryOperation.none &&
        state.categories == null) {
      return CategoryShimmerGrid(
        crossAxisCount: _getCrossAxisCount(context),
        itemCount: 8,
      );
    }
    // For CRUD operations, show current categories while overlay displays loading
    else if (state is CategoryLoading && state.categories != null) {
      final categoriesToShow = state.categories!;
      return _buildCategoriesList(context, categoriesToShow, l10n);
    }
    // Successfully loaded state
    else if (state is CategoriesLoaded) {
      final categoriesToShow = state.filteredCategories;

      // Handle empty search results
      if (categoriesToShow.isEmpty) {
        if (state.searchQuery.isNotEmpty) {
          return _buildNoSearchResults(context, l10n, state.searchQuery);
        }
        return _buildEmptyContent(context, l10n);
      }

      return _buildCategoriesList(context, categoriesToShow, l10n);
    }
    // Error state
    else if (state is CategoryError) {
      return _buildErrorContent(context, state, l10n);
    }
    // Default fallback
    else {
      return _buildEmptyContent(context, l10n);
    }
  }

  /// Builds the no search results UI when search returns empty.
  ///
  /// Displays:
  /// - Search icon
  /// - "No results" message
  /// - Search query
  /// - Clear search button
  Widget _buildNoSearchResults(
    BuildContext context,
    AppLocalizations l10n,
    String query,
  ) {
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
            Icon(Icons.search_off_rounded, size: 80.sp, color: Colors.grey),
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
              l10n.searchResultsFor(query),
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

  /// Builds the categories grid with all categories.
  ///
  /// Uses a responsive grid layout that adjusts column count based on screen width.
  /// Each category is displayed using a [CategoryCard] widget with edit/delete actions.
  Widget _buildCategoriesList(
    BuildContext context,
    List<CategoryEntity> categories,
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
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final category = categories[index];
        return CategoryCard(
          category: category,
          onEdit: () => context.go('/admin/categories/edit/${category.id}'),
          onDelete: () => _showDeleteConfirmation(context, category, l10n),
        );
      },
    );
  }

  /// Builds the error content when category loading fails.
  ///
  /// Displays:
  /// - Error icon
  /// - Error title
  /// - Error message
  /// - Retry button
  Widget _buildErrorContent(
    BuildContext context,
    CategoryError state,
    AppLocalizations l10n,
  ) {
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
            Icon(Icons.error_outline_rounded, size: 80.sp, color: colors.error),
            SizedBox(height: 24.h),
            Text(
              l10n.errorLoadingCategories,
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
                // Retry loading categories from API
                context.read<CategoryBloc>().add(LoadCategoriesEvent());
                context.read<AdminDataBloc>().add(RefreshCategoriesDataEvent());
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.tryAgain),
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

  /// Builds the empty content UI when no categories exist.
  ///
  /// Displays:
  /// - Category icon
  /// - Empty state title
  /// - Description message
  /// - Add first category button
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
            Icon(Icons.category_rounded, size: 80.sp, color: colors.primary),
            SizedBox(height: 24.h),
            Text(
              l10n.noCategories,
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.manageCategories,
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => context.go('/admin/categories/add'),
              icon: Icon(Icons.add_rounded, size: 18.sp),
              label: Text(l10n.addYourFirstCategory),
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

  /// Gets the appropriate number of columns for the grid based on screen width.
  ///
  /// Returns:
  /// - 4 columns for screens wider than 1400px
  /// - 3 columns for screens wider than 1000px
  /// - 2 columns for screens wider than 600px
  /// - 1 column for smaller screens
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

  /// Shows a confirmation dialog before deleting a category.
  ///
  /// Displays a warning dialog with:
  /// - Warning icon and title
  /// - Confirmation message
  /// - Cancel and Delete action buttons
  ///
  /// If confirmed, triggers the [DeleteCategoryEvent] in the CategoryBloc.
  void _showDeleteConfirmation(
    BuildContext context,
    CategoryEntity category,
    AppLocalizations l10n,
  ) {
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
            Icon(Icons.warning_rounded, color: colors.error, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              l10n.deleteCategory,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Text(
          l10n.confirmDeleteCategory,
          style: AppTextStyles.bodyLarge.copyWith(color: colors.textSecondary),
        ),
        actions: [
          // Cancel button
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
          // Delete button
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<CategoryBloc>().add(
                DeleteCategoryEvent(id: category.id),
              );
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
