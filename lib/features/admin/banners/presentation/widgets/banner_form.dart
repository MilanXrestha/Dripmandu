import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/banner_entity.dart';
import '../../../shared/presentation/cubit/image_upload_cubit.dart';

/// A form for creating or editing banner entities.
///
/// This form handles user input for all banner properties and provides
/// image upload functionality. It validates inputs and submits the form
/// when all requirements are met.
class BannerForm extends StatefulWidget {
  /// The banner to edit, or null if creating a new banner.
  final BannerEntity? banner;

  /// Indicates whether this is an edit operation (true) or create operation (false).
  final bool isEdit;

  /// Callback function triggered when the form is submitted with a valid banner.
  final Function(BannerEntity) onSubmit;

  /// Callback function triggered when the form is cancelled.
  final VoidCallback onCancel;

  /// Indicates whether the form is currently submitting data.
  final bool isSubmitting;

  const BannerForm({
    super.key,
    this.banner,
    this.isEdit = false,
    required this.onSubmit,
    required this.onCancel,
    this.isSubmitting = false,
  });

  @override
  State<BannerForm> createState() => _BannerFormState();
}

/// State class for [BannerForm], managing form state and animations.
class _BannerFormState extends State<BannerForm> with TickerProviderStateMixin {
  /// Global key for form validation.
  final _formKey = GlobalKey<FormState>();

  // Form controllers for text input fields.
  final _titleEnController = TextEditingController();
  final _titleNpController = TextEditingController();
  final _subtitleEnController = TextEditingController();
  final _subtitleNpController = TextEditingController();
  final _actionLinkController = TextEditingController();
  final _displayOrderController = TextEditingController();
  final _imageUrlController = TextEditingController();

  // Form state variables.
  String _imageUrl = '';
  File? _imageFile;
  bool _isActive = true;
  bool _isImageUploading = false;
  bool _isDragging = false;
  bool _showImageUrlField = false;

  // Animation controllers for UI effects.
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers for form entrance effects.
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    // Populate form fields with existing data or defaults.
    _initializeFormData();

    // Start the form entrance animation.
    _animationController.forward();
  }

  /// Initializes form fields with existing banner data if editing, or sets defaults for new banners.
  void _initializeFormData() {
    if (widget.banner != null) {
      _titleEnController.text = widget.banner!.titleEn;
      _titleNpController.text = widget.banner!.titleNp;
      _subtitleEnController.text = widget.banner!.subtitleEn;
      _subtitleNpController.text = widget.banner!.subtitleNp;
      _actionLinkController.text = widget.banner!.actionLink;
      _displayOrderController.text = widget.banner!.displayOrder.toString();
      _imageUrl = widget.banner!.imageUrl;
      _imageUrlController.text = widget.banner!.imageUrl;
      _isActive = widget.banner!.isActive;
    } else {
      // Set default display order for new banners.
      _displayOrderController.text = '0';
    }
  }

  @override
  void dispose() {
    // Clean up animation and text controllers to prevent memory leaks.
    _animationController.dispose();
    _titleEnController.dispose();
    _titleNpController.dispose();
    _subtitleEnController.dispose();
    _subtitleNpController.dispose();
    _actionLinkController.dispose();
    _displayOrderController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  /// Opens the gallery to pick an image for upload.
  Future<void> _pickImage() async {
    final colors = context.colors;

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
          _isImageUploading = true;
          _imageUrl = ''; // Clear previous URL when a new file is picked.
          _imageUrlController.clear();
        });

        // Initiate image upload process.
        context.read<ImageUploadCubit>().uploadImage(
          _imageFile!,
          folder: 'banners',
        );
      }
    } catch (e) {
      // Display error message if image selection fails.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
        ),
      );
    }
  }

  /// Handles files dropped via drag-and-drop functionality.
  void _handleDroppedFile(List<XFile> files) {
    if (files.isEmpty) return;

    try {
      final file = File(files.first.path);
      setState(() {
        _imageFile = file;
        _isImageUploading = true;
        _imageUrl = ''; // Clear previous URL when a new file is picked.
        _imageUrlController.clear();
      });

      // Initiate image upload process.
      context.read<ImageUploadCubit>().uploadImage(
        _imageFile!,
        folder: 'banners',
      );
    } catch (e) {
      // Display error message if dropped file processing fails.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing dropped file: $e')),
      );
    }
  }

  /// Applies the image URL from the URL input field to the form state.
  void _applyImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _imageUrl = url;
        _imageFile = null; // Clear file if URL is set.
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isDisabled = _isImageUploading || widget.isSubmitting;

    return BlocListener<ImageUploadCubit, ImageUploadState>(
      listener: (context, state) {
        if (state is ImageUploadLoading) {
          // Update state to indicate image upload in progress.
          setState(() {
            _isImageUploading = true;
          });
        } else if (state is ImageUploadSuccess) {
          // Update state with uploaded image URL and show success message.
          setState(() {
            _imageUrl = state.imageUrl;
            _imageUrlController.text = state.imageUrl;
            _isImageUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(l10n.imageUploadedSuccessfully),
              backgroundColor: colors.success,
              behavior: SnackBarBehavior.floating,
              margin: EdgeInsets.all(16.r),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
          );
        } else if (state is ImageUploadError) {
          // Reset uploading state and show error message.
          setState(() {
            _isImageUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${l10n.errorOccurred}: ${state.message}'),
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
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildBasicInfoSection(
                      context,
                      l10n,
                      isDarkMode,
                      isDisabled,
                    ),
                    SizedBox(height: 24.h),
                    _buildImageSection(context, l10n, isDarkMode, isDisabled),
                    SizedBox(height: 24.h),
                    _buildAdvancedSettingsSection(
                      context,
                      l10n,
                      isDarkMode,
                      isDisabled,
                    ),
                    SizedBox(height: 32.h),
                    _buildActionButtons(context, l10n, isDisabled),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the basic information section containing title, subtitle, and action link fields.
  Widget _buildBasicInfoSection(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
    bool isDisabled,
  ) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(24.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.basicInformation,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _titleEnController,
                  label: l10n.bannerTitleEn,
                  hintText: l10n.enterNameEn,
                  icon: Icons.title,
                  isDisabled: isDisabled,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.nameEnRequired;
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildTextField(
                  controller: _titleNpController,
                  label: l10n.bannerTitleNp,
                  hintText: l10n.enterNameNp,
                  icon: Icons.language,
                  isDisabled: isDisabled,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.nameNpRequired;
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _subtitleEnController,
                  label: l10n.bannerSubtitleEn,
                  hintText: l10n.enterDescriptionEn,
                  icon: Icons.short_text,
                  isDisabled: isDisabled,
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildTextField(
                  controller: _subtitleNpController,
                  label: l10n.bannerSubtitleNp,
                  hintText: l10n.enterDescriptionNp,
                  icon: Icons.short_text,
                  isDisabled: isDisabled,
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildTextField(
            controller: _actionLinkController,
            label: l10n.actionLink,
            hintText: l10n.bannerLinkHint,
            icon: Icons.link,
            isDisabled: isDisabled,
          ),
        ],
      ),
    );
  }

  /// Builds the image upload section with preview, drag-and-drop, and URL input functionality.
  Widget _buildImageSection(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
    bool isDisabled,
  ) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(24.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.bannerImage,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.bannerImageRecommendation,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 20.h),

          // Image drop zone with drag-and-drop support.
          DropTarget(
            onDragDone: (details) {
              if (!isDisabled) {
                _handleDroppedFile(details.files);
              }
            },
            onDragEntered: (_) => setState(() => _isDragging = true),
            onDragExited: (_) => setState(() => _isDragging = false),
            child: GestureDetector(
              onTap: isDisabled ? null : _pickImage,
              child: DottedBorder(
                options: RoundedRectDottedBorderOptions(
                  radius: Radius.circular(16.r),
                  color: _isDragging
                      ? colors.primary
                      : colors.primary.withOpacity(0.5),
                  strokeWidth: 2,
                  dashPattern: [6, 3],
                  borderPadding: EdgeInsets.zero,
                ),
                child: Container(
                  width: double.infinity,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: _isDragging
                        ? colors.primary.withOpacity(0.05)
                        : colors.surface.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: _buildImageContent(context, l10n),
                ),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          // Toggle button for image URL input field.
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.orEnterImageURL,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(width: 8.w),
              IconButton(
                icon: Icon(
                  _showImageUrlField
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: colors.primary,
                ),
                onPressed: isDisabled
                    ? null
                    : () {
                        setState(() {
                          _showImageUrlField = !_showImageUrlField;
                        });
                      },
              ),
            ],
          ),

          // Animated container for image URL input field.
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showImageUrlField ? 80.h : 0,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: _showImageUrlField ? 16.h : 0,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _imageUrlController,
                        enabled: !isDisabled,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textPrimary,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.enterImageURLHint,
                          prefixIcon: Icon(Icons.link_rounded, size: 20.sp),
                          contentPadding: EdgeInsets.symmetric(
                            vertical: 12.h,
                            horizontal: 16.w,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          filled: true,
                          fillColor: isDarkMode
                              ? colors.surface
                              : Colors.grey.shade50,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    ElevatedButton(
                      onPressed: isDisabled ? null : _applyImageUrl,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
                        ),
                        minimumSize: Size(0, 48.h),
                        foregroundColor: Colors.white,
                        backgroundColor: colors.primary,
                      ),
                      child: Text(l10n.applyURL),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the content area for the image section, displaying the current image or placeholders.
  Widget _buildImageContent(BuildContext context, AppLocalizations l10n) {
    if (_isImageUploading) {
      return _buildImageUploading(context, l10n);
    } else if (_imageFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Image.file(_imageFile!, fit: BoxFit.cover),
      );
    } else if (_imageUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Image.network(
          _imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _buildImagePlaceholder(context, l10n),
        ),
      );
    } else {
      return _buildImagePlaceholder(context, l10n);
    }
  }

  /// Builds the advanced settings section with display order and active status controls.
  Widget _buildAdvancedSettingsSection(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
    bool isDisabled,
  ) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(24.w),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.advancedSettings,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _displayOrderController,
                  label: l10n.displayOrder,
                  hintText: l10n.lowerOrderFirst,
                  icon: Icons.sort,
                  isDisabled: isDisabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                ),
              ),
              SizedBox(width: 20.w),
              Expanded(
                child: _buildCheckboxTile(
                  title: l10n.isActive,
                  subtitle: l10n.showBannerOnWebsite,
                  value: _isActive,
                  onChanged: isDisabled
                      ? null
                      : (value) => setState(() => _isActive = value ?? true),
                  isDarkMode: isDarkMode,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Builds a reusable text field with consistent styling and validation.
  Widget _buildTextField({
    TextEditingController? controller,
    String? initialValue,
    required String label,
    required String hintText,
    required IconData icon,
    bool isDisabled = false,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
  }) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(color: colors.textPrimary),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null,
          // Cannot have both controller and initialValue
          enabled: !isDisabled,
          validator: validator,
          onChanged: onChanged,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          style: AppTextStyles.bodyLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDarkMode
                ? colors.surface.withOpacity(0.5)
                : Colors.grey.shade50,
            hintText: hintText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
            prefixIcon: Icon(
              icon,
              size: 20.sp,
              color: isDisabled
                  ? colors.textSecondary.withOpacity(0.5)
                  : colors.textSecondary,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: 16.h,
              horizontal: 16.w,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.textPrimary.withOpacity(0.1),
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.textPrimary.withOpacity(0.1),
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: colors.error, width: 2),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(color: colors.error, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds a checkbox tile with title, subtitle, and toggle functionality.
  Widget _buildCheckboxTile({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool?)? onChanged,
    required bool isDarkMode,
  }) {
    final colors = context.colors;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDarkMode
            ? colors.surface.withOpacity(0.5)
            : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: value
              ? colors.primary.withOpacity(0.3)
              : colors.textPrimary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: colors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a loading indicator displayed during image upload.
  Widget _buildImageUploading(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: colors.primary, strokeWidth: 3.w),
          SizedBox(height: 16.h),
          Text(
            l10n.imageUploading,
            style: AppTextStyles.bodyLarge.copyWith(
              color: colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a placeholder displayed when no image is selected.
  Widget _buildImagePlaceholder(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDisabled = widget.isSubmitting || _isImageUploading;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_rounded,
            size: 48.sp,
            color: isDisabled
                ? colors.primary.withOpacity(0.5)
                : colors.primary,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.dragDropImage,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: isDisabled
                  ? colors.primary.withOpacity(0.5)
                  : colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            l10n.orUploadFrom,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          ElevatedButton.icon(
            onPressed: isDisabled ? null : _pickImage,
            icon: Icon(Icons.upload_file_rounded, size: 18.sp),
            label: Text(l10n.browse),
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the action buttons for cancelling or submitting the form.
  Widget _buildActionButtons(
    BuildContext context,
    AppLocalizations l10n,
    bool isDisabled,
  ) {
    final colors = context.colors;

    return Row(
      children: [
        // Cancel Button
        Expanded(
          child: SizedBox(
            height: 56.h,
            child: OutlinedButton(
              onPressed: isDisabled ? null : widget.onCancel,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: isDisabled
                      ? colors.textSecondary.withOpacity(0.3)
                      : colors.textSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                l10n.cancel,
                style: AppTextStyles.button.copyWith(
                  color: isDisabled
                      ? colors.textSecondary.withOpacity(0.3)
                      : colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: 16.w),

        // Submit Button
        Expanded(
          child: SizedBox(
            height: 56.h,
            child: ElevatedButton(
              onPressed: isDisabled ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                disabledBackgroundColor: colors.primary.withOpacity(0.3),
                disabledForegroundColor: Colors.white.withOpacity(0.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 3,
              ),
              child: Text(
                widget.isEdit ? l10n.updateBanner : l10n.createBanner,
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Validates the form and submits the banner data if valid.
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final colors = context.colors;
      final l10n = AppLocalizations.of(context)!;

      if (_imageUrl.isEmpty) {
        // Show error if no image is provided.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.imageRequired),
            backgroundColor: colors.error,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        );
        return;
      }

      // Create or update banner entity with form data.
      final banner = BannerEntity(
        id: widget.banner?.id ?? const Uuid().v4(),
        titleEn: _titleEnController.text.trim(),
        titleNp: _titleNpController.text.trim(),
        subtitleEn: _subtitleEnController.text.trim(),
        subtitleNp: _subtitleNpController.text.trim(),
        imageUrl: _imageUrl,
        actionLink: _actionLinkController.text.trim(),
        displayOrder: int.parse(_displayOrderController.text),
        isActive: _isActive,
      );

      // Submit the banner entity via the provided callback.
      widget.onSubmit(banner);
    }
  }
}
