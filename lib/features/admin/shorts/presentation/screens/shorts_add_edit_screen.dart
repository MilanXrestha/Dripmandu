import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/shorts_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../bloc/shorts_bloc.dart';
import '../bloc/shorts_event.dart';
import '../bloc/shorts_state.dart';
import '../widgets/shorts_form.dart';
import '../widgets/shorts_form_shimmer.dart';


class ShortAddEditScreen extends StatefulWidget {
  final String? id;

  const ShortAddEditScreen({Key? key, this.id}) : super(key: key);

  @override
  State<ShortAddEditScreen> createState() => _ShortAddEditScreenState();
}

class _ShortAddEditScreenState extends State<ShortAddEditScreen> with TickerProviderStateMixin {
  ShortEntity? _short;
  bool _isLoadingShort = false;
  bool _isSavingShort = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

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

    if (widget.id != null && widget.id!.isNotEmpty) {
      final adminDataState = context.read<AdminDataBloc>().state;

      ShortEntity? existingShort;
      try {
        existingShort = adminDataState.shorts.firstWhere(
              (short) => short.id == widget.id,
        );
      } catch (e) {
        existingShort = null;
      }

      if (existingShort != null && existingShort.id.isNotEmpty) {
        _short = existingShort;
      } else {
        _isLoadingShort = true;
        context.read<ShortBloc>().add(GetShortEvent(id: widget.id!));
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
    final isEdit = _short != null || widget.id != null;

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
                  child: BlocConsumer<ShortBloc, ShortState>(
                    listener: (context, state) {
                      if (state is ShortLoaded) {
                        setState(() {
                          _short = state.short;
                          _isLoadingShort = false;
                        });
                      }
                      else if (state is ShortLoading) {
                        if (state.operation == ShortOperation.create ||
                            state.operation == ShortOperation.update) {
                          setState(() {
                            _isSavingShort = true;
                          });
                        }
                      }
                      else if (state is ShortOperationSuccess) {
                        setState(() {
                          _isSavingShort = false;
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
                        context.go('/admin/shorts');
                      }
                      else if (state is ShortError) {
                        setState(() {
                          _isLoadingShort = false;
                          _isSavingShort = false;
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

        // Full-screen loading overlay for saving operations
        if (_isSavingShort)
          _buildSavingOverlay(context),
      ],
    );
  }

  Widget _buildSavingOverlay(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isEdit = widget.id != null || _short != null;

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
                isEdit ? 'Updating short...' : 'Creating short...',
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

  Widget _buildHeaderSection(BuildContext context, AppLocalizations l10n, bool isEdit) {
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
                  isEdit ? l10n.editShort ?? 'Edit Short' : l10n.addShort ?? 'Add Short',
                  style: TextStyle(
                    fontSize: 28.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isEdit ? 'Update short video information' : 'Create a new short video',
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
            child: InkWell(
              onTap: _isSavingShort ? null : () => context.go('/admin/shorts'),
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
        ],
      ),
    );
  }

  Widget _buildFormContent(BuildContext context, ShortState state, AppLocalizations l10n, bool isEdit) {
    if (_isLoadingShort && _short == null) {
      return const ShortFormShimmer();
    }

    return ShortForm(
      short: _short,
      isEdit: isEdit,
      isSubmitting: _isSavingShort,
      onSubmit: (updatedShort) {
        if (isEdit) {
          final shortWithId = ShortEntity(
            id: widget.id ?? _short?.id ?? '',
            titleEn: updatedShort.titleEn,
            titleNp: updatedShort.titleNp,
            descriptionEn: updatedShort.descriptionEn,
            descriptionNp: updatedShort.descriptionNp,
            videoUrl: updatedShort.videoUrl,
            thumbnailUrl: updatedShort.thumbnailUrl,
            productId: updatedShort.productId,
            viewCount: _short?.viewCount ?? 0,
            likeCount: _short?.likeCount ?? 0,
          );
          context.read<ShortBloc>().add(
            UpdateShortEvent(short: shortWithId),
          );
        } else {
          context.read<ShortBloc>().add(
            AddShortEvent(short: updatedShort),
          );
        }
      },
      onCancel: () {
        if (!_isSavingShort) {
          context.go('/admin/shorts');
        }
      },
    );
  }
}