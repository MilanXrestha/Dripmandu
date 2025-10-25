import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:shimmer/shimmer.dart';
import 'dart:convert';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/content_entity.dart';
import '../bloc/content_bloc.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';

class ContentEditorScreen extends StatefulWidget {
  final String contentType;

  const ContentEditorScreen({super.key, required this.contentType});

  @override
  State<ContentEditorScreen> createState() => _ContentEditorScreenState();
}

class _ContentEditorScreenState extends State<ContentEditorScreen>
    with TickerProviderStateMixin {
  // Text controllers
  final TextEditingController _titleEnController = TextEditingController();
  final TextEditingController _titleNpController = TextEditingController();

  // Quill controllers for rich text editing
  late QuillController _contentEnController;
  late QuillController _contentNpController;

  // Focus nodes and scroll controllers for editors
  final FocusNode _focusNodeEn = FocusNode();
  final FocusNode _focusNodeNp = FocusNode();
  final ScrollController _scrollControllerEn = ScrollController();
  final ScrollController _scrollControllerNp = ScrollController();

  // Tab controller
  late TabController _tabController;

  // Animation controllers
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // State flags
  bool _isLoading = true;
  bool _isDirty = false;
  bool _isSaving = false;
  String _contentId = '';

  @override
  void initState() {
    super.initState();

    // Initialize tab controller
    _tabController = TabController(length: 2, vsync: this);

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

    // Initialize quill controllers with empty documents
    _contentEnController = QuillController.basic();
    _contentNpController = QuillController.basic();

    // Add listeners for content changes
    _contentEnController.addListener(_onContentChanged);
    _contentNpController.addListener(_onContentChanged);
    _titleEnController.addListener(_onContentChanged);
    _titleNpController.addListener(_onContentChanged);

    // Check if content is already loaded in AdminDataBloc
    final adminState = context.read<AdminDataBloc>().state;
    if (adminState.contentItems.containsKey(widget.contentType)) {
      final content = adminState.contentItems[widget.contentType]!;
      _initializeFromContent(content);
      
    } else {
      _loadContent();
      
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _contentEnController.removeListener(_onContentChanged);
    _contentNpController.removeListener(_onContentChanged);
    _titleEnController.removeListener(_onContentChanged);
    _titleNpController.removeListener(_onContentChanged);
    _titleEnController.dispose();
    _titleNpController.dispose();
    _contentEnController.dispose();
    _contentNpController.dispose();
    _focusNodeEn.dispose();
    _focusNodeNp.dispose();
    _scrollControllerEn.dispose();
    _scrollControllerNp.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onContentChanged() {
    if (!_isLoading && !_isSaving && mounted) {
      setState(() => _isDirty = true);
    }
  }

  void _loadContent() {
    context.read<ContentBloc>().add(LoadContentEvent(widget.contentType));
  }

  void _initializeFromContent(ContentEntity content) {
    setState(() {
      _contentId = content.id;
      _titleEnController.text = content.titleEn;
      _titleNpController.text = content.titleNp;
      _isDirty = false;
      _isLoading = false;
    });
    _loadRichTextContent(content.contentEn, content.contentNp);
  }

  void _saveContent() {
    try {
      setState(() => _isSaving = true);

      // Convert Quill Delta to JSON
      final contentEnJson = jsonEncode(_contentEnController.document.toDelta().toJson());
      final contentNpJson = jsonEncode(_contentNpController.document.toDelta().toJson());

      final content = ContentEntity(
        id: _contentId,
        type: widget.contentType,
        titleEn: _titleEnController.text,
        titleNp: _titleNpController.text,
        contentEn: contentEnJson,
        contentNp: contentNpJson,
      );

      // This will update both API and all caches
      context.read<ContentBloc>().add(UpdateContentEvent(content));
    } catch (e) {
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving content: $e'),
          backgroundColor: context.colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      );
    }
  }

  void _loadRichTextContent(String contentEn, String contentNp) {
    setState(() => _isLoading = true);

    try {
      // Try to parse the content as JSON (Quill Delta)
      try {
        final deltaEn = jsonDecode(contentEn);
        _contentEnController.document = Document.fromJson(deltaEn);
      } catch (e) {
        // If parsing fails, set as plain text
        _contentEnController.document = Document()..insert(0, contentEn);
      }

      try {
        final deltaNp = jsonDecode(contentNp);
        _contentNpController.document = Document.fromJson(deltaNp);
      } catch (e) {
        // If parsing fails, set as plain text
        _contentNpController.document = Document()..insert(0, contentNp);
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final title = widget.contentType == 'privacy-policy'
        ? l10n.privacyPolicy
        : l10n.termsAndConditions;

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
                  child: BlocListener<AdminDataBloc, AdminDataState>(
                    listenWhen: (previous, current) =>
                    previous.contentItems != current.contentItems,
                    listener: (context, state) {
                      if (state.contentItems.containsKey(widget.contentType) &&
                          _contentId.isEmpty) {
                        final content = state.contentItems[widget.contentType]!;
                        _initializeFromContent(content);
                        
                      }
                    },
                    child: BlocConsumer<ContentBloc, ContentState>(
                      listener: (context, state) {
                        if (state is ContentLoaded) {
                          setState(() {
                            _contentId = state.content.id;
                            _titleEnController.text = state.content.titleEn;
                            _titleNpController.text = state.content.titleNp;
                            _isDirty = false;
                            _isSaving = false;
                          });
                          _loadRichTextContent(
                            state.content.contentEn,
                            state.content.contentNp,
                          );
                          
                        } else if (state is ContentUpdated) {
                          setState(() {
                            _isDirty = false;
                            _isSaving = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(l10n.documentSaved),
                              backgroundColor: colors.success,
                              behavior: SnackBarBehavior.floating,
                              margin: EdgeInsets.all(16.r),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          );
                        } else if (state is ContentError) {
                          setState(() {
                            _isSaving = false;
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
                        // First check AdminDataBloc for immediate data
                        final adminState = context.watch<AdminDataBloc>().state;

                        if (!_isLoading &&
                            _contentId.isEmpty &&
                            adminState.contentItems.containsKey(widget.contentType)) {
                          // Use Future.microtask to avoid setState during build
                          Future.microtask(() => _initializeFromContent(
                              adminState.contentItems[widget.contentType]!));
                          
                        }

                        if (state is ContentLoading &&
                            _contentId.isEmpty &&
                            !adminState.contentItems.containsKey(widget.contentType)) {
                          return SingleChildScrollView(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeaderSection(context, l10n, title),
                                SizedBox(height: 32.h),
                                _buildShimmerLoading(),
                              ],
                            ),
                          );
                        }

                        return SingleChildScrollView(
                          padding: EdgeInsets.all(24.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeaderSection(context, l10n, title),
                              SizedBox(height: 32.h),
                              _buildEditorCard(context),
                              SizedBox(height: 40.h),
                            ],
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

        // Full-screen loading overlay for saving operations
        if (_isSaving) _buildSavingOverlay(context),
      ],
    );
  }

  /// Builds the header section with title and back button
  Widget _buildHeaderSection(BuildContext context, AppLocalizations l10n, String title) {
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
                  title,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _isDirty ? l10n.unsavedChanges : l10n.contentManagement,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w500,
                    color: _isDirty ? colors.error : colors.textSecondary,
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
              onTap: _isSaving ? null : () => _handleBackPress(context),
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

  /// Builds the editor card containing tabs and content
  Widget _buildEditorCard(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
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
        children: [
          _buildTabBar(context),
          SizedBox(
            height: 600.h,
            child: _buildTabBarView(context),
          ),
          _buildBottomBar(context),
        ],
      ),
    );
  }

  /// Builds the tab bar for English/Nepali
  Widget _buildTabBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
        border: Border(
          bottom: BorderSide(
            color: isDarkMode
                ? Colors.white.withAlpha(25)
                : Colors.grey.withAlpha(38),
            width: 1,
          ),
        ),
      ),
      child: TabBar(
        controller: _tabController,
        labelColor: colors.primary,
        unselectedLabelColor: colors.textSecondary,
        labelStyle: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.bodyLarge.copyWith(
          fontWeight: FontWeight.w500,
        ),
        indicatorColor: colors.primary,
        indicatorWeight: 3,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.language, size: 18.sp),
                SizedBox(width: 8.w),
                Text(l10n.english),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.translate, size: 18.sp),
                SizedBox(width: 8.w),
                Text(l10n.nepali),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the tab bar view with content editors
  Widget _buildTabBarView(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return TabBarView(
      controller: _tabController,
      children: [
        // English Content Tab
        _buildContentTab(
          titleController: _titleEnController,
          quillController: _contentEnController,
          focusNode: _focusNodeEn,
          scrollController: _scrollControllerEn,
          titleLabel: '${l10n.title} (${l10n.english})',
          contentHint: l10n.startTypingHere,
        ),

        // Nepali Content Tab
        _buildContentTab(
          titleController: _titleNpController,
          quillController: _contentNpController,
          focusNode: _focusNodeNp,
          scrollController: _scrollControllerNp,
          titleLabel: '${l10n.title} (${l10n.nepali})',
          contentHint: l10n.startTypingHere,
        ),
      ],
    );
  }

  /// Builds individual content tab with title and rich text editor
  Widget _buildContentTab({
    required TextEditingController titleController,
    required QuillController quillController,
    required FocusNode focusNode,
    required ScrollController scrollController,
    required String titleLabel,
    required String contentHint,
  }) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title Field
          TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: titleLabel,
              labelStyle: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? Colors.white.withAlpha(38)
                      : Colors.grey.withAlpha(76),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide(
                  color: isDarkMode
                      ? Colors.white.withAlpha(38)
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
            ),
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 20.h),

          // Content Label
          Text(
            l10n.content,
            style: AppTextStyles.bodyLarge.copyWith(
              fontWeight: FontWeight.w600,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),

          // Quill Toolbar
          Container(
            decoration: BoxDecoration(
              color: isDarkMode
                  ? Colors.white.withAlpha(12)
                  : Colors.grey.withAlpha(25),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: isDarkMode
                    ? Colors.white.withAlpha(38)
                    : Colors.grey.withAlpha(76),
              ),
            ),
            child: QuillSimpleToolbar(
              controller: quillController,
              config: QuillSimpleToolbarConfig(
                buttonOptions: QuillSimpleToolbarButtonOptions(
                  base: QuillToolbarBaseButtonOptions(
                    afterButtonPressed: focusNode.requestFocus,
                  ),
                ),
                showAlignmentButtons: true,
                showColorButton: true,
                showBackgroundColorButton: true,
                showClearFormat: true,
                showCodeBlock: false,
                showInlineCode: false,
                showSearchButton: false,
                showDividers: true,
                multiRowsDisplay: false,
              ),
            ),
          ),
          SizedBox(height: 12.h),

          // Quill Editor
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDarkMode
                      ? Colors.white.withAlpha(38)
                      : Colors.grey.withAlpha(76),
                ),
                borderRadius: BorderRadius.circular(12.r),
                color: isDarkMode
                    ? Colors.white.withAlpha(12)
                    : Colors.white,
              ),
              child: QuillEditor(
                controller: quillController,
                focusNode: focusNode,
                scrollController: scrollController,
                config: QuillEditorConfig(
                  placeholder: contentHint,
                  padding: EdgeInsets.all(16.w),
                  autoFocus: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the bottom action bar with cancel and save buttons
  Widget _buildBottomBar(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        border: Border(
          top: BorderSide(
            color: isDarkMode
                ? Colors.white.withAlpha(25)
                : Colors.grey.withAlpha(38),
            width: 1,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Cancel Button
          TextButton(
            onPressed: _isSaving ? null : () => _handleBackPress(context),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 14.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              l10n.cancel,
              style: AppTextStyles.button.copyWith(
                color: colors.textSecondary,
                fontSize: 14.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // Save Button
          Container(
            decoration: BoxDecoration(
              color: _isDirty && !_isSaving ? colors.primary : Colors.grey,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: _isDirty && !_isSaving
                  ? [
                BoxShadow(
                  color: colors.primary.withAlpha(76),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isDirty && !_isSaving ? _saveContent : null,
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 14.h),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.save_rounded,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        l10n.save,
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
          ),
        ],
      ),
    );
  }

  /// Handles back button press with unsaved changes check
  void _handleBackPress(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    if (_isDirty) {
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
                l10n.unsavedChanges,
                style: AppTextStyles.h5.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          content: Text(
            l10n.unsavedChangesMessage,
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
                context.go('/admin/settings');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              child: Text(
                l10n.leave,
                style: AppTextStyles.button.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    } else {
      context.go('/admin/settings');
    }
  }

  /// Builds the saving overlay shown during save operations
  Widget _buildSavingOverlay(BuildContext context) {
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
                'Saving content...',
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

  /// Builds shimmer loading effect
  Widget _buildShimmerLoading() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDarkMode ? Colors.grey[800]! : Colors.grey[300]!;
    final highlightColor = isDarkMode ? Colors.grey[700]! : Colors.grey[100]!;
    final colors = context.colors;

    return Container(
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
      child: Shimmer.fromColors(
        baseColor: baseColor,
        highlightColor: highlightColor,
        child: Column(
          children: [
            // Tab bar shimmer
            Container(
              height: 56.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.r),
                  topRight: Radius.circular(20.r),
                ),
              ),
            ),
            // Content shimmer
            Container(
              height: 600.h,
              padding: EdgeInsets.all(24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title field shimmer
                  Container(
                    height: 56.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  SizedBox(height: 20.h),
                  // Content label shimmer
                  Container(
                    height: 24.h,
                    width: 100.w,
                    color: Colors.white,
                  ),
                  SizedBox(height: 12.h),
                  // Toolbar shimmer
                  Container(
                    height: 48.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  // Editor shimmer
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Bottom bar shimmer
            Container(
              height: 72.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20.r),
                  bottomRight: Radius.circular(20.r),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}