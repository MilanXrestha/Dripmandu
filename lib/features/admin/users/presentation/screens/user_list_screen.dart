import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/user_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/user_bloc.dart';
import '../widgets/user_list_item.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;

  Timer? _searchDebounceTimer;
  static const Duration _searchDebounceTime = Duration(milliseconds: 300);
  List<UserEntity> _filteredUsers = [];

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

    // Load users
    final adminDataState = context.read<AdminDataBloc>().state;
    final userState = context.read<UserBloc>().state;

    if (adminDataState.users.isNotEmpty) {
      context.read<UserBloc>().add(SetUsersEvent(adminDataState.users));
    } else if (userState is! UsersLoaded) {
      context.read<UserBloc>().add(const LoadUsersEvent());
      context.read<AdminDataBloc>().add(RefreshUsersDataEvent());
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

  void _filterUsers(String query, List<UserEntity> users) {
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = users;
      } else {
        _filteredUsers = users.where((user) {
          return user.fullName.toLowerCase().contains(query.toLowerCase()) ||
              user.email.toLowerCase().contains(query.toLowerCase()) ||
              user.phone.contains(query);
        }).toList();
      }
    });
  }

  void _onSearchChanged(String query, List<UserEntity> users) {
    _searchDebounceTimer?.cancel();
    _searchDebounceTimer = Timer(_searchDebounceTime, () {
      _filterUsers(query, users);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    _searchDebounceTimer?.cancel();
    final state = context.read<UserBloc>().state;
    if (state is UsersLoaded) {
      _filterUsers('', state.users);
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
        backgroundColor: colors.surface,
        body: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: Transform.translate(
                offset: Offset(0, _slideAnimation.value),
                child: BlocListener<AdminDataBloc, AdminDataState>(
                  listenWhen: (previous, current) =>
                  previous.users != current.users,
                  listener: (context, adminState) {
                    if (adminState.users.isNotEmpty) {
                      final userState = context.read<UserBloc>().state;
                      if (userState is! UserLoading) {
                        context.read<UserBloc>().add(
                          SetUsersEvent(adminState.users),
                        );
                      }
                    }
                  },
                  child: BlocConsumer<UserBloc, UserState>(
                    listener: (context, state) {
                      if (state is UserOperationSuccess) {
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

                        if (state.operation != UserOperation.none) {
                          context.read<AdminDataBloc>().add(RefreshUsersDataEvent());
                        }
                      } else if (state is UserError) {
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
                      } else if (state is UsersLoaded) {
                        _filterUsers(_searchController.text, state.users);
                      }
                    },
                    builder: (context, state) {
                      return RefreshIndicator(
                        onRefresh: () async {
                          _clearSearch();
                          context.read<UserBloc>().add(const RefreshUsersEvent());
                          context.read<AdminDataBloc>().add(RefreshUsersDataEvent());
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
    );
  }

  Widget _buildHeaderSection(
      BuildContext context,
      AppLocalizations l10n,
      UserState state,
      ) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int totalCount = 0;
    if (state is UsersLoaded) {
      totalCount = state.users.length;
    }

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
                  l10n.users,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Manage user accounts',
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
                  Icons.people_rounded,
                  color: Colors.white,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  '$totalCount',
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

  Widget _buildSearchSection(BuildContext context, UserState state) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    int resultCount = _filteredUsers.isEmpty && _searchController.text.isEmpty
        ? (state is UsersLoaded ? state.users.length : 0)
        : _filteredUsers.length;
    int totalCount = state is UsersLoaded ? state.users.length : 0;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
        children: [
          TextField(
            controller: _searchController,
            focusNode: _searchFocusNode,
            decoration: InputDecoration(
              hintText: 'Search users by name, email, or phone...',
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
                      : Colors.grey.withAlpha(76),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? colors.primary.withAlpha(38)
                      : Colors.grey.withAlpha(76),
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
                  ? Colors.white.withAlpha(12)
                  : Colors.grey.withAlpha(25),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textPrimary,
            ),
            onChanged: (value) {
              if (state is UsersLoaded) {
                _onSearchChanged(value, state.users);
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

  Widget _buildContent(
      BuildContext context,
      UserState state,
      AppLocalizations l10n,
      ) {
    if (state is UserLoading && state is! UsersLoaded) {
      return _buildShimmerLoading();
    }

    if (state is UsersLoaded) {
      final usersToShow = _filteredUsers.isEmpty && _searchController.text.isEmpty
          ? state.users
          : _filteredUsers;

      if (usersToShow.isEmpty) {
        if (_searchController.text.isNotEmpty) {
          return _buildNoSearchResults(context, l10n);
        }
        return _buildEmptyContent(context, l10n);
      }

      return _buildUsersList(context, usersToShow);
    }

    if (state is UserError) {
      return _buildErrorContent(context, state, l10n);
    }

    return _buildEmptyContent(context, l10n);
  }

  Widget _buildUsersList(BuildContext context, List<UserEntity> users) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: users.length,
      separatorBuilder: (context, index) => SizedBox(height: 16.h),
      itemBuilder: (context, index) {
        final user = users[index];
        return UserListItem(
          user: user,
          onTap: () => context.go('/admin/users/${user.id}'),
          onPromoteToAdmin: user.userRole == 'admin'
              ? null
              : () => _showRoleUpdateDialog(context, user),
          onDelete: () => _showDeleteConfirmation(context, user),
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
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No users match your search',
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
              Icons.people_outline_rounded,
              size: 80.sp,
              color: colors.primary,
            ),
            SizedBox(height: 24.h),
            Text(
              'No users found',
              style: AppTextStyles.h3.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              'No users to display',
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
      UserError state,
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
            Icon(
              Icons.error_outline_rounded,
              size: 80.sp,
              color: colors.error,
            ),
            SizedBox(height: 24.h),
            Text(
              'Failed to load users',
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
                context.read<UserBloc>().add(const LoadUsersEvent());
                context.read<AdminDataBloc>().add(RefreshUsersDataEvent());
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

  Widget _buildShimmerLoading() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[700]! : Colors.grey[100]!;
    final colors = context.colors;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 6,
        separatorBuilder: (context, index) => SizedBox(height: 16.h),
        itemBuilder: (context, index) => Container(
          height: 100.h,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16.r),
            border: Border.all(
              color: isDarkMode
                  ? colors.primary.withAlpha(38)
                  : Colors.grey.withAlpha(25),
              width: 1,
            ),
          ),
        ),
      ),
    );
  }

  void _showRoleUpdateDialog(BuildContext context, UserEntity user) {
    final l10n = AppLocalizations.of(context)!;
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
            Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withAlpha(25),
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Icon(
                Icons.admin_panel_settings_rounded,
                color: const Color(0xFFF59E0B),
                size: 24.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Text(
              'Update User Role',
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'User: ${user.fullName}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Email: ${user.email}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Current role: ${user.userRole}',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withAlpha(25),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: const Color(0xFFF59E0B).withAlpha(76),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_rounded,
                    color: const Color(0xFFF59E0B),
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'This will give the user full access to the admin panel.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
              context.read<UserBloc>().add(
                UpdateUserRoleEvent(
                  id: user.id,
                  role: 'admin',
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF59E0B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Text(
              'Promote to Admin',
              style: AppTextStyles.button.copyWith(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, UserEntity user) {
    final l10n = AppLocalizations.of(context)!;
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
              'Delete User',
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete ${user.fullName}?',
              style: AppTextStyles.bodyLarge.copyWith(
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 16.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: colors.error.withAlpha(25),
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: colors.error.withAlpha(76),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    color: colors.error,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'This action cannot be undone. All user data will be permanently deleted.',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
              context.read<UserBloc>().add(
                DeleteUserEvent(id: user.id),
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