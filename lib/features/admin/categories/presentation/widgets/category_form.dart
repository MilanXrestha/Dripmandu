import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:desktop_drop/desktop_drop.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/category_entity.dart';
import '../../../shared/presentation/cubit/image_upload_cubit.dart';

/// A form widget for creating or editing a category.
///
/// This form includes fields for category name in English and Nepali,
/// descriptions, and image upload functionality including drag-and-drop
/// and URL input options.
class CategoryForm extends StatefulWidget {
  /// The category being edited, null if creating a new category
  final CategoryEntity? category;

  /// Callback when form is submitted
  final Function(CategoryEntity) onSubmit;

  /// Callback when form is cancelled
  final VoidCallback onCancel;

  /// Whether this is an edit operation (true) or create operation (false)
  final bool isEdit;

  /// Whether the form is currently submitting
  final bool isSubmitting;

  const CategoryForm({
    Key? key,
    this.category,
    required this.onSubmit,
    required this.onCancel,
    this.isEdit = false,
    this.isSubmitting = false,
  }) : super(key: key);

  @override
  State<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<CategoryForm> with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _nameEnController = TextEditingController();
  final _nameNpController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _descriptionNpController = TextEditingController();
  final _imageUrlController = TextEditingController();

  // Animation controllers for UI effects
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  // Image state variables
  String _imageUrl = '';
  File? _imageFile;
  bool _isImageUploading = false;
  bool _isDragging = false;
  bool _showImageUrlField = false;

  @override
  void initState() {
    super.initState();

    // Initialize animation controllers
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

    // Initialize form data if editing an existing category
    if (widget.category != null) {
      _nameEnController.text = widget.category!.nameEn;
      _nameNpController.text = widget.category!.nameNp;
      _descriptionEnController.text = widget.category!.descriptionEn;
      _descriptionNpController.text = widget.category!.descriptionNp;
      _imageUrl = widget.category!.imageUrl;
      if (_imageUrl.isNotEmpty) {
        _imageUrlController.text = _imageUrl;
      }
    }

    // Start form entrance animation
    _animationController.forward();
  }

  @override
  void dispose() {
    // Clean up resources
    _animationController.dispose();
    _nameEnController.dispose();
    _nameNpController.dispose();
    _descriptionEnController.dispose();
    _descriptionNpController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  /// Opens gallery to pick an image
  Future<void> _pickImage() async {
    final colors = context.colors;

    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1024,
        maxHeight: 1024,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
          _isImageUploading = true;
          _imageUrl = '';  // Clear previous URL when new file is picked
          _imageUrlController.clear();
        });

        // Start upload process
        context.read<ImageUploadCubit>().uploadImage(_imageFile!, folder: 'categories');
      }
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error selecting image: $e'),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
    }
  }

  /// Handles files dropped via drag & drop
  void _handleDroppedFile(List<XFile> files) {
    if (files.isEmpty) return;

    try {
      final file = File(files.first.path);
      setState(() {
        _imageFile = file;
        _isImageUploading = true;
        _imageUrl = '';  // Clear previous URL when new file is picked
        _imageUrlController.clear();
      });

      // Start upload process
      context.read<ImageUploadCubit>().uploadImage(_imageFile!, folder: 'categories');
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error processing dropped file: $e')),
      );
    }
  }

  /// Applies the image URL from the URL input field
  void _applyImageUrl() {
    final url = _imageUrlController.text.trim();
    if (url.isNotEmpty) {
      setState(() {
        _imageUrl = url;
        _imageFile = null;  // Clear file if URL is set
      });
    }
  }

  /// Validates and submits the form
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final uploadState = context.read<ImageUploadCubit>().state;
      if (_isImageUploading || uploadState is ImageUploadLoading) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.waitForImageUpload),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
        );
        return;
      }

      // Create category entity from form data
      final category = CategoryEntity(
        id: widget.category?.id ?? '',
        nameEn: _nameEnController.text.trim(),
        nameNp: _nameNpController.text.trim(),
        descriptionEn: _descriptionEnController.text.trim(),
        descriptionNp: _descriptionNpController.text.trim(),
        imageUrl: _imageUrl,
        productCount: widget.category?.productCount ?? 0,
      );

      // Submit form data
      widget.onSubmit(category);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return MultiBlocListener(
      listeners: [
        // Image Upload Listener
        BlocListener<ImageUploadCubit, ImageUploadState>(
          listener: (context, state) {
            if (state is ImageUploadSuccess) {
              setState(() {
                _imageUrl = state.imageUrl;
                _isImageUploading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.uploadedSuccessfully),
                  backgroundColor: colors.success,
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.all(16.r),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              );
            } else if (state is ImageUploadError) {
              setState(() {
                _isImageUploading = false;
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: colors.error,
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.all(16.r),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                ),
              );
            } else if (state is ImageUploadLoading) {
              setState(() {
                _isImageUploading = true;
              });
            }
          },
        ),
      ],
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
                  children: [
                    // Image Upload Section
                    _buildImageUploadSection(context, l10n),
                    SizedBox(height: 32.h),

                    // Form Fields
                    _buildFormFields(context, l10n),
                    SizedBox(height: 32.h),

                    // Action Buttons
                    _buildActionButtons(context, l10n),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the image upload section with drag & drop and URL input
  Widget _buildImageUploadSection(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = _isImageUploading || widget.isSubmitting;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20), // Alpha 0.08
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38) // Alpha 0.15
              : Colors.grey.withAlpha(25), // Alpha 0.1
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.categoryImage,
            style: AppTextStyles.h5.copyWith(color: colors.textPrimary),
          ),
          SizedBox(height: 16.h),

          // Image drop zone with drag & drop support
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
                // Updated to use new DottedBorder API
                options: RoundedRectDottedBorderOptions(
                  radius: Radius.circular(16.r),
                  color: _isDragging
                      ? colors.primary
                      : colors.primary.withAlpha(128), // Alpha 0.5
                  strokeWidth: 2,
                  dashPattern: [6, 3],
                  borderPadding: EdgeInsets.zero,
                ),
                child: Container(
                  width: double.infinity,
                  height: 200.h,
                  decoration: BoxDecoration(
                    color: _isDragging
                        ? colors.primary.withAlpha(13) // Alpha 0.05
                        : colors.surface.withAlpha(128), // Alpha 0.5
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: _buildImageContent(context, l10n),
                ),
              ),
            ),
          ),

          SizedBox(height: 16.h),

          // Toggle between upload methods
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                l10n.orEnterImageURL,
                style: AppTextStyles.bodyMedium.copyWith(color: colors.textSecondary),
              ),
              SizedBox(width: 8.w),
              IconButton(
                icon: Icon(
                  _showImageUrlField ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: colors.primary,
                ),
                onPressed: isDisabled ? null : () {
                  setState(() {
                    _showImageUrlField = !_showImageUrlField;
                  });
                },
              ),
            ],
          ),

          // Image URL input field (shown/hidden)
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showImageUrlField ? 80.h : 0,
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: _showImageUrlField ? 16.h : 0),
                child: Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _imageUrlController,
                        enabled: !isDisabled,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: colors.textPrimary, // Ensures text is visible in both themes
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.enterImageURLHint,
                          prefixIcon: Icon(Icons.link_rounded, size: 20.sp),
                          contentPadding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          filled: true,
                          fillColor: isDarkMode ? colors.surface : Colors.grey.shade50,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    ElevatedButton(
                      onPressed: isDisabled ? null : _applyImageUrl,
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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

  /// Builds the image content area, showing the current image or placeholders
  Widget _buildImageContent(BuildContext context, AppLocalizations l10n) {
    if (_isImageUploading) {
      return _buildUploadingIndicator(context, l10n);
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

  /// Builds the uploading indicator when an image is being uploaded
  Widget _buildUploadingIndicator(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            color: colors.primary,
            strokeWidth: 3.w,
          ),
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

  /// Builds the placeholder when no image is selected
  Widget _buildImagePlaceholder(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDisabled = widget.isSubmitting;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate_rounded,
            size: 48.sp,
            color: isDisabled ? colors.primary.withAlpha(128) : colors.primary,
          ),
          SizedBox(height: 12.h),
          Text(
            l10n.dragDropImage,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: isDisabled ? colors.primary.withAlpha(128) : colors.primary,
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

  /// Builds the form fields section (name, description)
  Widget _buildFormFields(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = _isImageUploading || widget.isSubmitting;

    return Container(
      padding: EdgeInsets.all(24.w),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20), // Alpha 0.08
              blurRadius: 15,
              spreadRadius: 0,
              offset: const Offset(0, 5),
            ),
        ],
        border: Border.all(
          color: isDarkMode
              ? colors.primary.withAlpha(38) // Alpha 0.15
              : Colors.grey.withAlpha(25), // Alpha 0.1
          width: 1,
        ),
      ),
      child: Column(
        children: [
          // English Name Field
          _buildTextField(
            controller: _nameEnController,
            label: l10n.nameEn,
            hintText: l10n.nameEnHint,
            icon: Icons.category_rounded,
            isDisabled: isDisabled,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.nameEnRequired;
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),

          // Nepali Name Field
          _buildTextField(
            controller: _nameNpController,
            label: l10n.nameNp,
            hintText: l10n.nameNpHint,
            icon: Icons.language_rounded,
            isDisabled: isDisabled,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.nameNpRequired;
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),

          // English Description Field
          _buildTextField(
            controller: _descriptionEnController,
            label: l10n.englishDescriptionOptional,
            hintText: l10n.descriptionEnHint,
            icon: Icons.description_rounded,
            isDisabled: isDisabled,
            maxLines: 3,
          ),
          SizedBox(height: 20.h),

          // Nepali Description Field
          _buildTextField(
            controller: _descriptionNpController,
            label: l10n.nepaliDescriptionOptional,
            hintText: l10n.descriptionNpHint,
            icon: Icons.description_rounded,
            isDisabled: isDisabled,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  /// Builds a text field with consistent styling
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    bool isDisabled = false,
    String? Function(String?)? validator,
    int maxLines = 1,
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
          enabled: !isDisabled,
          validator: validator,
          maxLines: maxLines,
          style: AppTextStyles.bodyLarge.copyWith(
            color: colors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDarkMode
                ? colors.surface.withAlpha(128) // Alpha 0.5
                : Colors.grey.shade50,
            hintText: hintText,
            hintStyle: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
            prefixIcon: Icon(
              icon,
              size: 20.sp,
              color: isDisabled ?
              colors.textSecondary.withAlpha(128) : // Alpha 0.5
              colors.textSecondary,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.textPrimary.withAlpha(25), // Alpha 0.1
                width: 1,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12.r),
              borderSide: BorderSide(
                color: colors.textPrimary.withAlpha(25), // Alpha 0.1
                width: 1,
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
          ),
        ),
      ],
    );
  }

  /// Builds the action buttons section (cancel/submit)
  Widget _buildActionButtons(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDisabled = _isImageUploading || widget.isSubmitting;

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
                  color: isDisabled ?
                  colors.textSecondary.withAlpha(77) : // Alpha 0.3
                  colors.textSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                // Fix for dark mode
                foregroundColor: colors.textSecondary,
              ),
              child: Text(
                l10n.cancel,
                style: AppTextStyles.button.copyWith(
                  color: isDisabled ?
                  colors.textSecondary.withAlpha(77) : // Alpha 0.3
                  colors.textSecondary,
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
                disabledBackgroundColor: colors.primary.withAlpha(77), // Alpha 0.3
                disabledForegroundColor: Colors.white.withAlpha(128), // Alpha 0.5
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 3,
              ),
              child: Text(
                widget.isEdit ? l10n.updateCategory : l10n.createCategory,
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}