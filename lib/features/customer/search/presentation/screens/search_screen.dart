import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../products/presentation/widgets/product_card.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../widgets/search_shimmer.dart';

/// Main search screen with instant suggestions and results
/// Implements cache-first search strategy for instant feedback
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final SearchBloc _searchBloc;
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _searchBloc = di.sl<SearchBloc>();
    _searchBloc.add(const SearchInitializedEvent());
    _controller = TextEditingController();
    _focusNode = FocusNode();

    // Auto-focus search field when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isNepali = Localizations.localeOf(context).languageCode == 'ne';

    return BlocProvider.value(
      value: _searchBloc,
      child: Scaffold(
        backgroundColor: context.colors.background,
        body: Column(
          children: [
            // Search bar with back button
            _buildSearchAppBar(context, l10n, isDarkMode),

            // Main content area
            Expanded(
              child: BlocBuilder<SearchBloc, SearchState>(
                builder: (context, state) {
                  // Show loading shimmer during search
                  if (state.status == SearchStatus.searching && state.isSearching) {
                    return const SearchShimmer();
                  }

                  // Show search results
                  if (state.status == SearchStatus.loaded && state.results.isNotEmpty) {
                    return _buildSearchResults(context, state, isNepali, l10n);
                  }

                  // Show no results message
                  if (state.status == SearchStatus.loaded && state.results.isEmpty && state.query.isNotEmpty) {
                    return _buildNoResults(context, l10n, state.query);
                  }

                  // Show error state
                  if (state.status == SearchStatus.error) {
                    return _buildError(context, l10n, state.errorMessage);
                  }

                  // Show suggestions and history
                  return _buildSuggestionsAndHistory(context, state, l10n, isDarkMode);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds search app bar with back button and search field
  Widget _buildSearchAppBar(
      BuildContext context,
      AppLocalizations l10n,
      bool isDarkMode,
      ) {
    return Container(
      padding: EdgeInsets.only(
        left: 8.w,
        right: 16.w,
        top: MediaQuery.of(context).padding.top + 8.h,
        bottom: 12.h,
      ),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border(
          bottom: BorderSide(
            color: context.colors.textSecondary.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: Icon(
              Icons.arrow_back_rounded,
              color: context.colors.textPrimary,
              size: 24.r,
            ),
            onPressed: () => context.pop(),
          ),

          // Search text field
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                return Container(
                  height: 44.h,
                  decoration: BoxDecoration(
                    color: isDarkMode
                        ? Colors.white.withOpacity(0.05)
                        : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: isDarkMode
                          ? Colors.white.withOpacity(0.08)
                          : Colors.black.withOpacity(0.06),
                      width: 1,
                    ),
                  ),
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    style: TextStyle(
                      fontSize: 15.sp,
                      color: context.colors.textPrimary,
                    ),
                    decoration: InputDecoration(
                      hintText: l10n.searchProducts,
                      hintStyle: TextStyle(
                        color: context.colors.textSecondary,
                        fontSize: 15.sp,
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: context.colors.textSecondary,
                        size: 22.r,
                      ),
                      suffixIcon: _controller.text.isNotEmpty
                          ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: context.colors.textSecondary,
                          size: 20.r,
                        ),
                        onPressed: () {
                          _controller.clear();
                          _searchBloc.add(const SearchClearedEvent());
                          _focusNode.requestFocus();
                        },
                      )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {}); // Update clear button visibility
                      _searchBloc.add(SearchQueryChangedEvent(value));
                    },
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        _searchBloc.add(SearchSubmittedEvent(value));
                        _focusNode.unfocus();
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Builds search results grid
  Widget _buildSearchResults(
      BuildContext context,
      SearchState state,
      bool isNepali,
      AppLocalizations l10n,
      ) {
    return Column(
      children: [
        // Results count header
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          child: Text(
            '${state.results.length} ${state.results.length == 1 ? 'result' : 'results'} for "${state.query}"',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: context.colors.textSecondary,
            ),
          ),
        ),

        // Product grid
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.56,
              crossAxisSpacing: 12.w,
              mainAxisSpacing: 12.h,
            ),
            itemCount: state.results.length,
            itemBuilder: (context, index) {
              final product = state.results[index];
              return ProductCard(
                product: product,
                onTap: () {
                  // Product tap handled by ProductCard
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Builds suggestions and history section
  Widget _buildSuggestionsAndHistory(
      BuildContext context,
      SearchState state,
      AppLocalizations l10n,
      bool isDarkMode,
      ) {
    final hasSuggestions = state.suggestions.isNotEmpty;
    final hasHistory = state.history.isNotEmpty;

    if (!hasSuggestions && !hasHistory) {
      return _buildEmptySearchState(context, l10n, isDarkMode);
    }

    return ListView(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      children: [
        // Suggestions section
        if (hasSuggestions) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Text(
              l10n.suggestions,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
          ),
          SizedBox(height: 12.h),
          ...state.suggestions.map((suggestion) {
            return _buildSuggestionItem(
              context,
              suggestion,
              Icons.search_rounded,
              isDarkMode,
            );
          }).toList(),
          if (hasHistory) SizedBox(height: 24.h),
        ],

        // Search history section
        if (hasHistory) ...[
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.recentSearches,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: context.colors.textPrimary,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    _showClearHistoryDialog(context, l10n, isDarkMode);
                  },
                  child: Text(
                    l10n.clearAll,
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: context.colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          ...state.history.take(10).map((item) {
            return _buildHistoryItem(context, item.query, isDarkMode);
          }).toList(),
        ],
      ],
    );
  }

  /// Builds individual suggestion item
  Widget _buildSuggestionItem(
      BuildContext context,
      String text,
      IconData icon,
      bool isDarkMode,
      ) {
    return InkWell(
      onTap: () {
        _controller.text = text;
        _searchBloc.add(SearchSuggestionTappedEvent(text));
        _focusNode.unfocus();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                icon,
                size: 18.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: context.colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.north_west_rounded,
              size: 18.r,
              color: context.colors.textSecondary.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds individual history item with remove button
  Widget _buildHistoryItem(
      BuildContext context,
      String query,
      bool isDarkMode,
      ) {
    return InkWell(
      onTap: () {
        _controller.text = query;
        _searchBloc.add(SearchSubmittedEvent(query));
        _focusNode.unfocus();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        child: Row(
          children: [
            Container(
              width: 36.r,
              height: 36.r,
              decoration: BoxDecoration(
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Icon(
                Icons.history_rounded,
                size: 18.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(width: 14.w),
            Expanded(
              child: Text(
                query,
                style: TextStyle(
                  fontSize: 15.sp,
                  color: context.colors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.close_rounded,
                size: 20.r,
                color: context.colors.textSecondary,
              ),
              onPressed: () {
                _searchBloc.add(SearchHistoryItemRemovedEvent(query));
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Builds empty search state
  Widget _buildEmptySearchState(
      BuildContext context,
      AppLocalizations l10n,
      bool isDarkMode,
      ) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100.r,
              height: 100.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.06),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.search_rounded,
                size: 50.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.startSearching,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Search for products, categories, and more',
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds no results state
  Widget _buildNoResults(
      BuildContext context,
      AppLocalizations l10n,
      String query,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100.r,
              height: 100.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.06),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 50.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.noSearchResults,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              '${l10n.noResultsFor} "$query"',
              style: TextStyle(
                fontSize: 14.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            Text(
              'Try searching with different keywords',
              style: TextStyle(
                fontSize: 13.sp,
                color: context.colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds error state
  Widget _buildError(
      BuildContext context,
      AppLocalizations l10n,
      String errorMessage,
      ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100.r,
              height: 100.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.03),
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withOpacity(0.1)
                      : Colors.black.withOpacity(0.06),
                  width: 2,
                ),
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 50.r,
                color: context.colors.textSecondary,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.somethingWentWrong,
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: context.colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                errorMessage,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: context.colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows confirmation dialog before clearing history
  void _showClearHistoryDialog(
      BuildContext context,
      AppLocalizations l10n,
      bool isDarkMode,
      ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        title: Text(
          'Clear Search History',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
        content: Text(
          'Are you sure you want to clear all search history?',
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(
              l10n.cancel,
              style: TextStyle(
                color: context.colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _searchBloc.add(const SearchHistoryClearedEvent());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: isDarkMode ? Colors.white : Colors.black,
              foregroundColor: isDarkMode ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 10.h,
              ),
            ),
            child: const Text(
              'Clear',
              style: TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}