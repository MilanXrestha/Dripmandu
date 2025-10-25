import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:shimmer/shimmer.dart';
import 'package:quick_cart/core/theme/app_colors_extension.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/localization/cubit/localization_cubit.dart';
import '../../../../../core/localization/cubit/localization_state.dart';
import '../../../../../core/resources/app_colors.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/contents/domain/usecases/content_usecases.dart';
import '../../../../admin/contents/domain/entities/content_entity.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  bool _isLoading = true;
  bool _isRefreshing = false;
  ContentEntity? _content;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadContent(forceRefresh: false);
  }

  Future<void> _loadContent({bool forceRefresh = false}) async {
    // Only show loading shimmer on first load (no cached content)
    if (_content == null && !forceRefresh) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    } else {
      setState(() {
        _isRefreshing = true;
        _errorMessage = null;
      });
    }

    try {
      final contentUseCases = di.sl<ContentUseCases>();

      final content = await contentUseCases.getContent(
        'terms-conditions',
        forceRefresh: forceRefresh,
      );

      if (mounted) {
        setState(() {
          _content = content;
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
          _isRefreshing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        backgroundColor: colors.background,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.textPrimary),
          onPressed: () => context.pop(),
        ),
        title: Text(
          l10n.termsConditions,
          style: AppTextStyles.h4.copyWith(
            color: colors.textPrimary,
          ),
        ),
        //  Add refresh button
        actions: [
          if (_content != null && !_isRefreshing)
            IconButton(
              icon: Icon(Icons.refresh, color: colors.textPrimary),
              onPressed: () => _loadContent(forceRefresh: true),
              tooltip: 'Refresh',
            ),
        ],
      ),
      body: _buildBody(colors, l10n),
    );
  }

  Widget _buildBody(AppColors colors, AppLocalizations l10n) {
    // Show shimmer only on first load
    if (_isLoading && _content == null) {
      return _buildShimmerLoading(colors);
    }

    // Show error if no content and has error
    if (_errorMessage != null && _content == null) {
      return _buildErrorView(colors, l10n);
    }

    // Show empty if no content and no error
    if (_content == null) {
      return _buildEmptyView(colors, l10n);
    }

    // Show content (with refresh indicator)
    return BlocBuilder<LocalizationCubit, LocalizationState>(
      builder: (context, localizationState) {
        final isNepali = localizationState.locale.languageCode == 'ne';
        final title = isNepali
            ? (_content!.titleNp.isNotEmpty ? _content!.titleNp : _content!.titleEn)
            : _content!.titleEn;
        final content = isNepali
            ? (_content!.contentNp.isNotEmpty ? _content!.contentNp : _content!.contentEn)
            : _content!.contentEn;

        return RefreshIndicator(
          onRefresh: () => _loadContent(forceRefresh: true),
          color: colors.primary,
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Card
                    _buildHeaderCard(title, colors),
                    SizedBox(height: 16.h),

                    // Content Card
                    _buildContentCard(content, colors),
                    SizedBox(height: 24.h),
                  ],
                ),
              ),

              // Show loading overlay when refreshing
              if (_isRefreshing)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 8.h),
                    color: colors.primary.withOpacity(0.1),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16.r,
                          height: 16.r,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(colors.primary),
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          'Updating...',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: colors.primary,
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
      },
    );
  }

  Widget _buildHeaderCard(String title, AppColors colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [Colors.indigo.shade700, Colors.blue.shade600]
              : [Colors.indigo, Colors.blue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.indigo.withOpacity(0.3),
            blurRadius: 12.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Icon(
              Icons.description,
              color: Colors.white,
              size: 32.sp,
            ),
          ),
          SizedBox(height: 16.h),
          Text(
            title,
            style: AppTextStyles.h3.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_content!.updatedAt.isNotEmpty) ...[
            SizedBox(height: 8.h),
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 14.sp,
                  color: Colors.white.withOpacity(0.9),
                ),
                SizedBox(width: 4.w),
                Text(
                  'Last Updated: ${_formatDate(_content!.updatedAt)}',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContentCard(String content, AppColors colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: colors.textSecondary.withOpacity(0.1),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withOpacity(0.3)
                : Colors.grey.withOpacity(0.08),
            blurRadius: 8.r,
            offset: Offset(0, 4.h),
          ),
        ],
      ),
      child: Html(
        data: content,
        style: {
          "body": Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
            fontSize: FontSize(14.sp),
            color: colors.textPrimary,
            lineHeight: LineHeight(1.6),
          ),
          "h1": Style(
            fontSize: FontSize(24.sp),
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
            margin: Margins.only(top: 16, bottom: 8),
          ),
          "h2": Style(
            fontSize: FontSize(20.sp),
            fontWeight: FontWeight.bold,
            color: colors.textPrimary,
            margin: Margins.only(top: 16, bottom: 8),
          ),
          "h3": Style(
            fontSize: FontSize(18.sp),
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
            margin: Margins.only(top: 12, bottom: 6),
          ),
          "p": Style(
            fontSize: FontSize(14.sp),
            color: colors.textPrimary,
            margin: Margins.only(bottom: 12),
          ),
          "ul": Style(
            margin: Margins.only(left: 16, bottom: 12),
            color: colors.textPrimary,
          ),
          "ol": Style(
            margin: Margins.only(left: 16, bottom: 12),
            color: colors.textPrimary,
          ),
          "li": Style(
            fontSize: FontSize(14.sp),
            color: colors.textPrimary,
            margin: Margins.only(bottom: 8),
          ),
          "a": Style(
            color: colors.primary,
            textDecoration: TextDecoration.underline,
          ),
          "strong": Style(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
          "b": Style(
            color: colors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        },
      ),
    );
  }

  Widget _buildShimmerLoading(AppColors colors) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Shimmer
          Shimmer.fromColors(
            baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
            child: Container(
              width: double.infinity,
              height: 160.h,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16.r),
              ),
            ),
          ),
          SizedBox(height: 16.h),

          // Content Shimmer
          Shimmer.fromColors(
            baseColor: isDark ? Colors.grey[800]! : Colors.grey[300]!,
            highlightColor: isDark ? Colors.grey[700]! : Colors.grey[100]!,
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 400.h,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                SizedBox(height: 12.h),
                Container(
                  width: double.infinity,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(AppColors colors, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: colors.error.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 80.sp,
                color: colors.error,
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              l10n.failedToLoad,
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              _errorMessage ?? l10n.error,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.h),
            ElevatedButton.icon(
              onPressed: () => _loadContent(forceRefresh: true),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.retry),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: 32.w,
                  vertical: 16.h,
                ),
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

  Widget _buildEmptyView(AppColors colors, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24.w),
              decoration: BoxDecoration(
                color: colors.textSecondary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.description_outlined,
                size: 80.sp,
                color: colors.textSecondary.withOpacity(0.5),
              ),
            ),
            SizedBox(height: 24.h),
            Text(
              'No content available',
              style: AppTextStyles.h5.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Terms & conditions content has not been set up yet.',
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}