import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../../../users/domain/entities/user_entity.dart';
import '../../../users/presentation/bloc/user_bloc.dart';
import '../bloc/notification_bloc.dart';

class SendNotificationScreen extends StatefulWidget {
  const SendNotificationScreen({Key? key}) : super(key: key);

  @override
  State<SendNotificationScreen> createState() => _SendNotificationScreenState();
}

class _SendNotificationScreenState extends State<SendNotificationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  String _selectedType = 'general';
  String _referenceId = '';
  List<String> _selectedUserIds = [];
  bool _sendToAll = true;
  bool _isSending = false;
  bool _isUserLoading = false;
  List<UserEntity> _users = [];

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

    // Check if we already have users in the global state
    final adminDataState = context.read<AdminDataBloc>().state;

    if (adminDataState.users.isNotEmpty) {
      setState(() {
        _users = adminDataState.users;
      });
    } else {
      setState(() {
        _isUserLoading = true;
      });
      context.read<UserBloc>().add(LoadUsersEvent());
      context.read<AdminDataBloc>().add(RefreshUsersDataEvent());
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (!_sendToAll && _selectedUserIds.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.pleaseSelectAtLeastOneUser),
            backgroundColor: context.colors.error,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        );
        return;
      }

      setState(() {
        _isSending = true;
      });

      context.read<NotificationBloc>().add(SendNotificationEvent(
        title: _titleController.text.trim(),
        body: _bodyController.text.trim(),
        type: _selectedType,
        referenceId: _referenceId,
        userIds: _sendToAll ? null : _selectedUserIds,
        sendToAll: _sendToAll,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Stack(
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
                  child: MultiBlocListener(
                    listeners: [
                      BlocListener<NotificationBloc, NotificationState>(
                        listener: (context, state) {
                          if (state is NotificationSent) {
                            setState(() {
                              _isSending = false;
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
                            context.go('/admin/notifications');
                          } else if (state is NotificationError) {
                            setState(() {
                              _isSending = false;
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
                      ),
                      BlocListener<UserBloc, UserState>(
                        listener: (context, state) {
                          if (state is UsersLoaded) {
                            setState(() {
                              _users = state.users;
                              _isUserLoading = false;
                            });
                          } else if (state is UserError) {
                            setState(() {
                              _isUserLoading = false;
                            });
                          }
                        },
                      ),
                      BlocListener<AdminDataBloc, AdminDataState>(
                        listenWhen: (previous, current) =>
                        previous.users != current.users,
                        listener: (context, adminState) {
                          if (adminState.users.isNotEmpty) {
                            setState(() {
                              _users = adminState.users;
                              _isUserLoading = false;
                            });
                          }
                        },
                      ),
                    ],
                    child: SingleChildScrollView(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderSection(context, l10n),
                          SizedBox(height: 32.h),
                          _buildFormCard(context),
                          SizedBox(height: 40.h),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Full-screen loading overlay for sending operations
        if (_isSending) _buildSendingOverlay(context),
      ],
    );
  }

  /// Builds the header section
  Widget _buildHeaderSection(BuildContext context, AppLocalizations l10n) {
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
                  l10n.sendNotification,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'Send push notifications to users',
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
            child: InkWell(
              onTap: _isSending ? null : () => context.go('/admin/notifications'),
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
                    'Back',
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

  /// Builds the form card
  Widget _buildFormCard(BuildContext context) {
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, 'Notification Details', Icons.edit_notifications_rounded),
            SizedBox(height: 24.h),

            _buildNotificationTypeSection(context),
            SizedBox(height: 24.h),

            _buildInputField(
              controller: _titleController,
              label: AppLocalizations.of(context)!.notificationTitle,
              hintText: AppLocalizations.of(context)!.enterNotificationTitle,
              prefixIcon: Icons.title_rounded,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppLocalizations.of(context)!.titleRequired;
                }
                return null;
              },
            ),
            SizedBox(height: 20.h),

            _buildInputField(
              controller: _bodyController,
              label: AppLocalizations.of(context)!.notificationBody,
              hintText: AppLocalizations.of(context)!.enterNotificationBody,
              prefixIcon: Icons.message_rounded,
              maxLines: 5,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return AppLocalizations.of(context)!.bodyRequired;
                }
                return null;
              },
            ),

            if (_selectedType == 'order' || _selectedType == 'product') ...[
              SizedBox(height: 24.h),
              _buildReferenceIdField(context),
            ],

            SizedBox(height: 32.h),
            _buildSectionTitle(context, AppLocalizations.of(context)!.recipients, Icons.people_rounded),
            SizedBox(height: 20.h),

            _buildRecipientSection(context),
            SizedBox(height: 32.h),

            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    final colors = context.colors;

    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8.w),
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(25),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(
            icon,
            size: 20.sp,
            color: colors.primary,
          ),
        ),
        SizedBox(width: 12.w),
        Text(
          title,
          style: AppTextStyles.h5.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationTypeSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.notificationType,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: [
            _buildTypeChip('general', l10n.general, Icons.info_rounded),
            _buildTypeChip('promotion', l10n.promotion, Icons.campaign_rounded),
            _buildTypeChip('order', l10n.order, Icons.shopping_bag_rounded),
            _buildTypeChip('product', l10n.product, Icons.inventory_rounded),
            _buildTypeChip('system', l10n.system, Icons.admin_panel_settings_rounded),
          ],
        ),
      ],
    );
  }

  Widget _buildTypeChip(String type, String label, IconData icon) {
    final isSelected = _selectedType == type;
    final colors = context.colors;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
          if (type != 'order' && type != 'product') {
            _referenceId = '';
          }
        });
      },
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.primary.withAlpha(25),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.primary.withAlpha(isSelected ? 0 : 76),
            width: isSelected ? 0 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18.sp,
              color: isSelected ? Colors.white : colors.primary,
            ),
            SizedBox(width: 8.w),
            Text(
              label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isSelected ? Colors.white : colors.primary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReferenceIdField(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hint = _selectedType == 'order' ? l10n.enterOrderId : l10n.enterProductId;
    final label = _selectedType == 'order' ? l10n.orderId : l10n.productId;

    return _buildInputField(
      controller: TextEditingController(text: _referenceId),
      label: label,
      hintText: hint,
      prefixIcon: _selectedType == 'order' ? Icons.receipt_rounded : Icons.inventory_rounded,
      onChanged: (value) {
        setState(() {
          _referenceId = value.trim();
        });
      },
    );
  }

  Widget _buildRecipientSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38)
              : Colors.grey.withAlpha(76),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile(
            title: Text(
              l10n.sendToAllUsers,
              style: AppTextStyles.bodyLarge.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Text(
                l10n.notificationWillBeSentToAllUsers,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
            value: _sendToAll,
            activeColor: colors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (value) {
              setState(() {
                _sendToAll = value;
              });
            },
          ),
          if (!_sendToAll) ...[
            SizedBox(height: 20.h),
            _buildUserSelector(context),
          ],
        ],
      ),
    );
  }

  Widget _buildUserSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_isUserLoading) {
      return _buildUserSelectorShimmer();
    }

    if (_users.isEmpty) {
      return Container(
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: colors.error.withAlpha(25),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: colors.error.withAlpha(76),
          ),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_rounded, color: colors.error),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                l10n.noUsersFound,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _isUserLoading = true;
                });
                context.read<UserBloc>().add(LoadUsersEvent());
              },
              child: Text(l10n.retry),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.selectUsers} (${_selectedUserIds.length} ${l10n.selected})',
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        Container(
          height: 250.h,
          decoration: BoxDecoration(
            border: Border.all(
              color: isDarkMode
                  ? colors.primary.withAlpha(38)
                  : Colors.grey.withAlpha(76),
            ),
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: ListView.separated(
            itemCount: _users.length,
            separatorBuilder: (context, index) => Divider(height: 1.h),
            itemBuilder: (context, index) {
              final user = _users[index];
              final isSelected = _selectedUserIds.contains(user.id);

              return CheckboxListTile(
                title: Text(
                  user.fullName,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                subtitle: Text(
                  user.email,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                value: isSelected,
                activeColor: colors.primary,
                dense: true,
                onChanged: (selected) {
                  setState(() {
                    if (selected == true) {
                      _selectedUserIds.add(user.id);
                    } else {
                      _selectedUserIds.remove(user.id);
                    }
                  });
                },
              );
            },
          ),
        ),
        if (_selectedUserIds.isEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            l10n.pleaseSelectAtLeastOneUser,
            style: AppTextStyles.bodySmall.copyWith(
              color: colors.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildUserSelectorShimmer() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[700]! : Colors.grey[100]!;

    return Shimmer.fromColors(
      baseColor: baseColor,
      highlightColor: highlightColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 150.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            height: 250.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData prefixIcon,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    int maxLines = 1,
  }) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary.withAlpha(153),
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: colors.textSecondary,
              size: 22.sp,
            ),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.error,
                width: 2,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.error,
                width: 2,
              ),
            ),
            filled: true,
            fillColor: isDarkMode
                ? Colors.white.withAlpha(12)
                : Colors.grey.withAlpha(25),
          ),
          style: AppTextStyles.bodyMedium.copyWith(
            color: colors.textPrimary,
          ),
          validator: validator,
          maxLines: maxLines,
          enabled: !_isSending,
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isSending ? null : () => context.go('/admin/notifications'),
            style: OutlinedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 16.h),
              side: BorderSide(color: colors.primary),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              l10n.cancel,
              style: AppTextStyles.button.copyWith(
                color: colors.primary,
              ),
            ),
          ),
        ),
        SizedBox(width: 16.w),
        Expanded(
          child: Container(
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
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isSending ? null : _submitForm,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 20.sp,
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          l10n.sendNotification,
                          style: AppTextStyles.button.copyWith(
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSendingOverlay(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: Colors.black.withAlpha(128),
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
                'Sending notification...',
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
}