import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/storage/local/hive_manager.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../categories/presentation/widgets/search_box.dart';
import '../../domain/entities/shorts_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/shorts_bloc.dart';
import '../bloc/shorts_event.dart';
import '../bloc/shorts_state.dart';
import '../widgets/shorts_card.dart';
import '../widgets/shorts_shimmer.dart';


class ShortListScreen extends StatefulWidget {
  const ShortListScreen({super.key});

  @override
  State<ShortListScreen> createState() => _ShortListScreenState();
}

class _ShortListScreenState extends State<ShortListScreen> with TickerProviderStateMixin {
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

    // Initialize shorts immediately
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeShorts();
    });
  }

  void _initializeShorts() async {
    final adminDataState = context.read<AdminDataBloc>().state;
    final shortState = context.read<ShortBloc>().state;

    
    
    

    // Check if we have corrupted data
    bool hasCorruptedData = false;
    if (adminDataState.shorts.isNotEmpty) {
      hasCorruptedData = adminDataState.shorts.any((short) =>
      short.titleEn.isEmpty && short.titleNp.isEmpty
      );
    }

    if (hasCorruptedData) {
      
      await HiveManager.clearBox(HiveManager.shortsBoxName);
      context.read<ShortBloc>().add(RefreshShortsEvent());
      context.read<AdminDataBloc>().add(RefreshShortsDataEvent());
    } else if (adminDataState.shorts.isNotEmpty && shortState is! ShortsLoaded) {
      
      context.read<ShortBloc>().add(
        SetShortsEvent(adminDataState.shorts),
      );
    } else if (adminDataState.shorts.isEmpty && shortState is ShortInitial) {
      
      context.read<ShortBloc>().add(LoadShortsEvent());
    } else if (shortState is ShortInitial && adminDataState.shorts.isNotEmpty) {
      
      context.read<ShortBloc>().add(
        SetShortsEvent(adminDataState.shorts),
      );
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
      
      context.read<ShortBloc>().add(SearchShortsEvent(query: query));
    });
  }

  void _clearSearch() {
    
    _searchController.clear();
    _searchFocusNode.unfocus();
    _searchDebounceTimer?.cancel();
    context.read<ShortBloc>().add(ClearSearchEvent());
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
        listenWhen: (previous, current) => previous.shorts != current.shorts,
        listener: (context, adminState) {
          
          if (adminState.shorts.isNotEmpty) {
            final shortState = context.read<ShortBloc>().state;
            if (shortState is! ShortsLoaded ||
                (shortState as ShortsLoaded).shorts.length != adminState.shorts.length) {
              
              context.read<ShortBloc>().add(
                SetShortsEvent(adminState.shorts),
              );
            }
          }
        },
        child: Stack(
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
                      child: BlocConsumer<ShortBloc, ShortState>(
                        listener: (context, state) {
                          
                          if (state is ShortOperationSuccess) {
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
                          } else if (state is ShortError) {
                            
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
                          } else if (state is ShortsLoaded) {
                            
                            
                          }
                        },
                        builder: (context, state) {
                          return RefreshIndicator(
                            onRefresh: () async {
                              
                              _clearSearch();
                              context.read<ShortBloc>().add(RefreshShortsEvent());
                              context.read<AdminDataBloc>().add(RefreshShortsDataEvent());
                              await Future.delayed(const Duration(milliseconds: 1500));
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
                                  _buildContent(context, state, l10n, isDarkMode, colors.primary),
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

            // Loading overlay for CRUD operations
            BlocBuilder<ShortBloc, ShortState>(
              builder: (context, state) {
                if (state is ShortLoading && state.operation != ShortOperation.none) {
                  String message = '';
                  switch (state.operation) {
                    case ShortOperation.create:
                      message = 'Creating short...';
                      break;
                    case ShortOperation.update:
                      message = 'Updating short...';
                      break;
                    case ShortOperation.delete:
                      message = 'Deleting short...';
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

  Widget _buildLoadingOverlay(BuildContext context, String message) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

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
                style: TextStyle(
                  fontSize: 16.sp,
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

  Widget _buildHeaderSection(BuildContext context, AppLocalizations l10n, ShortState state) {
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
                  l10n.shorts ?? 'Shorts',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _getSubtitle(state),
                  style: TextStyle(
                    fontSize: 16.sp,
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
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.video_library_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  _getShortCount(state),
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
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

  Widget _buildSearchSection(BuildContext context, ShortState state) {
    return SearchBox(
      controller: _searchController,
      focusNode: _searchFocusNode,
      hintText: 'Search shorts by title or description...',
      onChanged: _onSearchChanged,
      onClear: _clearSearch,
      isSearching: false,
      resultCount: state is ShortsLoaded ? state.filteredShorts.length : 0,
      totalCount: state is ShortsLoaded ? state.shorts.length : 0,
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
            color: colors.primary.withOpacity(0.4),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => context.go('/admin/shorts/add'),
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
                  l10n.addShort,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getSubtitle(ShortState state) {
    if (state is ShortLoading && state.operation == ShortOperation.none) {
      return 'Loading shorts...';
    } else if (state is ShortsLoaded) {
      if (state.searchQuery.isNotEmpty) {
        return 'Search results for "${state.searchQuery}"';
      }
      return 'Manage your short video content';
    } else if (state is ShortError) {
      return 'Error loading shorts';
    } else {
      return 'Manage your short video content';
    }
  }

  String _getShortCount(ShortState state) {
    if (state is ShortLoading && state.operation == ShortOperation.none) {
      return '...';
    } else if (state is ShortsLoaded) {
      if (state.searchQuery.isNotEmpty) {
        return '${state.filteredShorts.length}/${state.shorts.length}';
      }
      return '${state.shorts.length}';
    } else if (state is ShortLoading && state.shorts != null) {
      return '${state.shorts!.length}';
    } else {
      return '0';
    }
  }

  Widget _buildContent(
      BuildContext context,
      ShortState state,
      AppLocalizations l10n,
      bool isDarkMode,
      Color primaryColor,
      ) {
    

    // Show shimmer loading only for initial load
    if (state is ShortLoading && state.operation == ShortOperation.none && state.shorts == null) {
      return ShortShimmerGrid(
        crossAxisCount: _getCrossAxisCount(context),
        itemCount: 8,
      );
    }
    // For CRUD operations, show current shorts and let overlay handle loading indicator
    else if (state is ShortLoading && state.shorts != null) {
      final shortsToShow = state.shorts!;
      return _buildShortsList(context, shortsToShow, l10n);
    }
    else if (state is ShortsLoaded) {
      final shortsToShow = state.filteredShorts;

      
      
      
      
      

      if (shortsToShow.isEmpty) {
        if (state.searchQuery.isNotEmpty) {
          return _buildNoSearchResults(context, l10n, state.searchQuery);
        }
        return _buildEmptyContent(context, l10n);
      }

      return _buildShortsList(context, shortsToShow, l10n);
    } else if (state is ShortError) {
      return _buildErrorContent(context, state, l10n);
    } else {
      return _buildEmptyContent(context, l10n);
    }
  }

  Widget _buildNoSearchResults(BuildContext context, AppLocalizations l10n, String query) {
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
              Icons.search_off_rounded,
              size: 80.sp,
              color: Colors.grey,
            ),
            SizedBox(height: 24.h),
            Text(
              'No results found',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'No shorts match "$query"\nTry a different search term',
              style: TextStyle(
                fontSize: 16.sp,
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: _clearSearch,
              icon: Icon(Icons.clear_rounded, size: 18.sp),
              label: Text('Clear Search'),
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

  Widget _buildShortsList(
      BuildContext context,
      List<ShortEntity> shorts,
      AppLocalizations l10n,
      ) {
    

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: _getCrossAxisCount(context),
        crossAxisSpacing: 20.w,
        mainAxisSpacing: 20.h,
        childAspectRatio: 0.6, // For vertical video aspect
      ),
      itemCount: shorts.length,
      itemBuilder: (context, index) {
        final short = shorts[index];
        
        return ShortCard(
          short: short,
          onEdit: () => context.go('/admin/shorts/edit/${short.id}'),
          onDelete: () => _showDeleteConfirmation(context, short, l10n),
        );
      },
    );
  }

  Widget _buildErrorContent(
      BuildContext context,
      ShortError state,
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
              Icons.error_outline_rounded,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoadShorts ?? 'Failed to load shorts',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              state.message,
              style: TextStyle(
                fontSize: 16.sp,
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () {
                context.read<ShortBloc>().add(LoadShortsEvent());
                context.read<AdminDataBloc>().add(RefreshShortsDataEvent());
              },
              icon: Icon(Icons.refresh_rounded, size: 18.sp),
              label: Text(l10n.retry ?? 'Retry'),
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

  Widget _buildEmptyContent(
      BuildContext context,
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
              Icons.video_library_rounded,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No Shorts Found',
              style: TextStyle(
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'Create your first short video to engage customers',
              style: TextStyle(
                fontSize: 16.sp,
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 32.h),
            ElevatedButton.icon(
              onPressed: () => context.go('/admin/shorts/add'),
              icon: Icon(Icons.add_rounded, size: 18.sp),
              label: Text(l10n.addYourFirstShort ?? 'Add Your First Short'),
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

  void _showDeleteConfirmation(BuildContext context, ShortEntity short, AppLocalizations l10n) {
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
              l10n.deleteShort ?? 'Delete Short',
              style: TextStyle(
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: colors.textPrimary,
              ),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete "${short.titleEn}"?',
          style: TextStyle(
            fontSize: 16.sp,
            color: colors.textSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              l10n.cancel ?? 'Cancel',
              style: TextStyle(
                color: colors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<ShortBloc>().add(DeleteShortEvent(id: short.id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              l10n.delete ?? 'Delete',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}