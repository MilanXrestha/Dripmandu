import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:desktop_drop/desktop_drop.dart';
import 'package:dotted_border/dotted_border.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../categories/presentation/bloc/category_bloc.dart';
import '../../../categories/presentation/bloc/category_event.dart';
import '../../../categories/presentation/bloc/category_state.dart';
import '../../domain/entities/product_entity.dart';
import '../../../shared/presentation/cubit/image_upload_cubit.dart';
import '../../../categories/domain/entities/category_entity.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';

/// A form for creating or editing product information.
///
/// Features a multi-section form with inputs for basic info, pricing,
/// categorization, features, images (with drag & drop), and variants.
class ProductForm extends StatefulWidget {
  final ProductEntity? product;
  final Function(ProductEntity) onSubmit;
  final VoidCallback onCancel;
  final bool isEdit;
  final bool isSubmitting;

  const ProductForm({
    super.key,
    this.product,
    required this.onSubmit,
    required this.onCancel,
    this.isEdit = false,
    this.isSubmitting = false,
  });

  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameEnController = TextEditingController();
  final _nameNpController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _descriptionNpController = TextEditingController();
  final _priceController = TextEditingController();
  final _discountPriceController = TextEditingController();
  final _stockController = TextEditingController();
  final _imageUrlController = TextEditingController();

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  String _selectedCategoryId = '';
  bool _isFeatured = false;
  bool _isNewArrival = false;
  bool _isBestDeal = false;
  bool _isTopRated = false;
  List<ProductImageEntity> _images = [];
  List<ProductVariantEntity> _variants = [];
  File? _imageFile;
  bool _isImageUploading = false;
  List<CategoryEntity> _categories = [];
  bool _categoriesLoaded = false;
  bool _isDirectImageUrl = false;
  bool _isDragging = false; // For drag and drop functionality

  @override
  void initState() {
    super.initState();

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

    // Load categories from AdminDataBloc first, then CategoryBloc if needed
    _loadCategoriesFromAdminData();

    if (widget.product != null) {
      _nameEnController.text = widget.product!.nameEn;
      _nameNpController.text = widget.product!.nameNp;
      _descriptionEnController.text = widget.product!.descriptionEn;
      _descriptionNpController.text = widget.product!.descriptionNp;
      _priceController.text = widget.product!.price.toString();
      _discountPriceController.text =
          widget.product!.discountPrice?.toString() ?? '';
      _stockController.text = widget.product!.stockQuantity.toString();
      _selectedCategoryId = widget.product!.categoryId;
      _isFeatured = widget.product!.isFeatured;
      _isNewArrival = widget.product!.isNewArrival;
      _isBestDeal = widget.product!.isBestDeal;
      _isTopRated = widget.product!.isTopRated;
      _images = List.from(widget.product!.images);
      _variants = List.from(widget.product!.variants);
    }

    _animationController.forward();
  }

  void _loadCategoriesFromAdminData() {
    // Get categories from AdminDataBloc immediately
    final adminDataState = context.read<AdminDataBloc>().state;

    
    print(
      'AdminDataBloc categories count: ${adminDataState.categories.length}',
    );

    if (adminDataState.categories.isNotEmpty) {
      setState(() {
        _categories = adminDataState.categories;
        _categoriesLoaded = true;
        // Set default category if none selected
        if (_selectedCategoryId.isEmpty && _categories.isNotEmpty) {
          _selectedCategoryId = _categories.first.id;
        }
      });
      
    } else {
      
      // Only load from CategoryBloc if AdminDataBloc doesn't have categories
      context.read<CategoryBloc>().add(LoadCategoriesEvent());
    }
    
  }

  @override
  void dispose() {
    _animationController.dispose();
    _nameEnController.dispose();
    _nameNpController.dispose();
    _descriptionEnController.dispose();
    _descriptionNpController.dispose();
    _priceController.dispose();
    _discountPriceController.dispose();
    _stockController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  /// Picks an image from gallery using image picker
  Future<void> _pickImage() async {
    final l10n = AppLocalizations.of(context)!;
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
        });

        context.read<ImageUploadCubit>().uploadImage(
          _imageFile!,
          folder: 'products',
        );
      }
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorSelectingImage),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
    }
  }

  /// Handles dropped files from drag & drop
  void _handleDroppedFile(List<XFile> files) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    if (files.isEmpty) return;

    try {
      final file = File(files.first.path);
      setState(() {
        _imageFile = file;
        _isImageUploading = true;
      });

      context.read<ImageUploadCubit>().uploadImage(_imageFile!, folder: 'products');

      // Show feedback to user
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.imageUploading),
          backgroundColor: colors.primary,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
    } catch (e) {
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorProcessingFile),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
  }
  }

  /// Adds an image URL directly
  void _addImageUrl() {
    final url = _imageUrlController.text.trim();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.enterValidImageUrl),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
      return;
    }

    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.enterValidUrl),
          backgroundColor: colors.error,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.r),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        ),
      );
      return;
    }

    final newImageId = const Uuid().v4();
    final newImage = ProductImageEntity(
      id: newImageId,
      productId: widget.product?.id ?? '',
      imageUrl: url,
      isPrimary: _images.isEmpty, // First image is primary
    );

    setState(() {
      _images.add(newImage);
      _imageUrlController.clear();
      _isDirectImageUrl = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.imageUrlAddedSuccessfully),
        backgroundColor: colors.success,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.r),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
      ),
    );
  }

  /// Adds a new empty variant to the product
  void _addVariant() {
    final newVariantId = const Uuid().v4();
    final newVariant = ProductVariantEntity(
      id: newVariantId,
      productId: widget.product?.id ?? '',
      size: '',
      color: '',
      priceAdjustment: 0,
      stockQuantity: 0,
    );

    setState(() {
      _variants.add(newVariant);
    });
  }

  /// Updates a variant at the specified index
  void _updateVariant(
      int index, {
        String? size,
        String? color,
        double? priceAdjustment,
        int? stockQuantity,
      }) {
    if (index < 0 || index >= _variants.length) return;

    setState(() {
      _variants[index] = ProductVariantEntity(
        id: _variants[index].id,
        productId: _variants[index].productId,
        size: size ?? _variants[index].size,
        color: color ?? _variants[index].color,
        priceAdjustment: priceAdjustment ?? _variants[index].priceAdjustment,
        stockQuantity: stockQuantity ?? _variants[index].stockQuantity,
      );
    });
  }

  /// Removes a variant at the specified index
  void _removeVariant(int index) {
    if (index < 0 || index >= _variants.length) return;

    setState(() {
      _variants.removeAt(index);
    });
  }

  /// Submits the form after validation
  void _submitForm() {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    if (_formKey.currentState!.validate()) {
      final uploadState = context.read<ImageUploadCubit>().state;
      if (_isImageUploading || uploadState is ImageUploadLoading) {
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

      if (_images.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.addAtLeastOneImage),
            backgroundColor: colors.error,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
        );
        return;
      }

      final product = ProductEntity(
        id: widget.product?.id ?? '',
        nameEn: _nameEnController.text.trim(),
        nameNp: _nameNpController.text.trim(),
        descriptionEn: _descriptionEnController.text.trim(),
        descriptionNp: _descriptionNpController.text.trim(),
        price: double.parse(_priceController.text),
        discountPrice: _discountPriceController.text.isNotEmpty
            ? double.parse(_discountPriceController.text)
            : null,
        categoryId: _selectedCategoryId,
        stockQuantity: int.parse(_stockController.text),
        isFeatured: _isFeatured,
        isNewArrival: _isNewArrival,
        isBestDeal: _isBestDeal,
        isTopRated: _isTopRated,
        images: _images,
        variants: _variants,
      );

      widget.onSubmit(product);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return MultiBlocListener(
      listeners: [
        // Listen to AdminDataBloc for category updates
        BlocListener<AdminDataBloc, AdminDataState>(
          listenWhen: (previous, current) =>
          previous.categories != current.categories,
          listener: (context, state) {
            print(
              'AdminDataBloc categories updated: ${state.categories.length}',
            );
            if (state.categories.isNotEmpty && !_categoriesLoaded) {
              setState(() {
                _categories = state.categories;
                _categoriesLoaded = true;
                // Set default category if none selected
                if (_selectedCategoryId.isEmpty && _categories.isNotEmpty) {
                  _selectedCategoryId = _categories.first.id;
                }
              });
            }
          },
        ),
        // Category BLoC Listener (fallback)
        BlocListener<CategoryBloc, CategoryState>(
          listener: (context, state) {
            if (state is CategoriesLoaded && !_categoriesLoaded) {
              print(
                'Categories loaded from CategoryBloc: ${state.categories.length}',
              );
              setState(() {
                _categories = state.categories;
                _categoriesLoaded = true;
                // Set default category if none selected
                if (_selectedCategoryId.isEmpty && _categories.isNotEmpty) {
                  _selectedCategoryId = _categories.first.id;
                }
              });
            }
          },
        ),
        // Image Upload Listener
        BlocListener<ImageUploadCubit, ImageUploadState>(
          listener: (context, state) {
            if (state is ImageUploadSuccess) {
              final newImageId = const Uuid().v4();
              final newImage = ProductImageEntity(
                id: newImageId,
                productId: widget.product?.id ?? '',
                imageUrl: state.imageUrl,
                isPrimary: _images.isEmpty, // First image is primary
              );

              setState(() {
                _images.add(newImage);
                _isImageUploading = false;
                _imageFile = null;
              });

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.uploadedSuccessfully),
                  backgroundColor: colors.success,
                  behavior: SnackBarBehavior.floating,
                  margin: EdgeInsets.all(16.r),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
              );
            } else if (state is ImageUploadError) {
              setState(() {
                _isImageUploading = false;
                _imageFile = null;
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
                    // Basic Information Section
                    _buildBasicInfoSection(context),
                    SizedBox(height: 24.h),

                    // Pricing Section
                    _buildPricingSection(context),
                    SizedBox(height: 24.h),

                    // Category Section
                    _buildCategorySection(context),
                    SizedBox(height: 24.h),

                    // Features Section
                    _buildFeaturesSection(context),
                    SizedBox(height: 24.h),

                    // Images Section
                    _buildImagesSection(context),
                    SizedBox(height: 24.h),

                    // Variants Section
                    _buildVariantsSection(context),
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

  Widget _buildBasicInfoSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.basicInformation,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),
          _buildTextField(
            controller: _nameEnController,
            label: l10n.nameEn,
            hintText: l10n.nameEnHint,
            icon: Icons.inventory_2_outlined,
            isDisabled: isDisabled,
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return l10n.nameEnRequired;
              }
              return null;
            },
          ),
          SizedBox(height: 20.h),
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
          _buildTextField(
            controller: _descriptionEnController,
            label: l10n.englishDescriptionOptional,
            hintText: l10n.descriptionEnHint,
            icon: Icons.description_rounded,
            isDisabled: isDisabled,
            maxLines: 3,
          ),
          SizedBox(height: 20.h),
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

  Widget _buildPricingSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.pricingAndStock,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _priceController,
                  label: l10n.regularPrice,
                  hintText: l10n.enterPrice,
                  icon: Icons.attach_money_rounded,
                  isDisabled: isDisabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return l10n.priceRequired;
                    }
                    final price = double.tryParse(value);
                    if (price == null || price <= 0) {
                      return l10n.enterValidPrice;
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildTextField(
                  controller: _discountPriceController,
                  label: l10n.discountPrice,
                  hintText: l10n.optional,
                  icon: Icons.local_offer_rounded,
                  isDisabled: isDisabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d+\.?\d{0,2}'),
                    ),
                  ],
                  validator: (value) {
                    if (value != null && value.isNotEmpty) {
                      final discountPrice = double.tryParse(value);
                      final regularPrice = double.tryParse(_priceController.text) ?? 0;
                      if (discountPrice == null) {
                        return l10n.enterValidPrice;
                      }
                      if (discountPrice >= regularPrice) {
                        return l10n.discountPriceMustBeLower;
                      }
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildTextField(
            controller: _stockController,
            label: l10n.stockQuantity,
            hintText: l10n.enterStock,
            icon: Icons.inventory_rounded,
            isDisabled: isDisabled,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: (value) {
              if (value == null || value.isEmpty) {
                return l10n.stockQuantityRequired;
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.category,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),

          // Show categories immediately if loaded, otherwise show loading
          if (!_categoriesLoaded)
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.orange.withAlpha(25), // Alpha 0.1
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Colors.orange.withAlpha(76), // Alpha 0.3
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 20.w,
                    height: 20.h,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.w,
                      color: colors.primary,
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      l10n.loadingCategories,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else if (_categories.isEmpty)
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: colors.error.withAlpha(25), // Alpha 0.1
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: colors.error.withAlpha(76), // Alpha 0.3
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: colors.error, size: 20.sp),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      l10n.noCategories,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            DropdownButtonFormField<String>(
              value:
              _selectedCategoryId.isNotEmpty &&
                  _categories.any((c) => c.id == _selectedCategoryId)
                  ? _selectedCategoryId
                  : (_categories.isNotEmpty ? _categories.first.id : null),
              decoration: InputDecoration(
                labelText: l10n.selectCategory,
                labelStyle: TextStyle(
                  color: colors.textSecondary,
                ),
                prefixIcon: Icon(
                  Icons.category_rounded,
                  color: isDisabled
                      ? colors.textSecondary.withAlpha(128) // Alpha 0.5
                      : colors.textSecondary,
                  size: 20.sp,
                ),
                filled: true,
                fillColor: isDarkMode
                    ? colors.surface.withAlpha(128) // Alpha 0.5
                    : Colors.grey.shade50,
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
                  borderSide: BorderSide(color: colors.primary, width: 2),
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: 16.h,
                  horizontal: 16.w,
                ),
              ),
              dropdownColor: isDarkMode ? colors.surface : Colors.white,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w500,
              ),
              items: _categories.map((category) {
                return DropdownMenuItem<String>(
                  value: category.id,
                  child: Text('${category.nameEn} (${category.nameNp})'),
                );
              }).toList(),
              onChanged: isDisabled
                  ? null
                  : (value) {
                if (value != null) {
                  setState(() {
                    _selectedCategoryId = value;
                  });
                }
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return l10n.selectCategoryRequired;
                }
                return null;
              },
            ),
        ],
      ),
    );
  }

  Widget _buildFeaturesSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.productFeatures,
            style: AppTextStyles.h5.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 16.h),
          _buildCheckboxTile(
            title: l10n.featuredProduct,
            subtitle: l10n.featuredProductDesc,
            value: _isFeatured,
            onChanged: isDisabled
                ? null
                : (value) => setState(() => _isFeatured = value ?? false),
          ),
          _buildCheckboxTile(
            title: l10n.newArrival,
            subtitle: l10n.newArrivalDesc,
            value: _isNewArrival,
            onChanged: isDisabled
                ? null
                : (value) => setState(() => _isNewArrival = value ?? false),
          ),
          _buildCheckboxTile(
            title: l10n.bestDeal,
            subtitle: l10n.bestDealDesc,
            value: _isBestDeal,
            onChanged: isDisabled
                ? null
                : (value) => setState(() => _isBestDeal = value ?? false),
          ),
          _buildCheckboxTile(
            title: l10n.topRated,
            subtitle: l10n.topRatedDesc,
            value: _isTopRated,
            onChanged: isDisabled
                ? null
                : (value) => setState(() => _isTopRated = value ?? false),
          ),
        ],
      ),
    );
  }

  Widget _buildImagesSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = _isImageUploading || widget.isSubmitting;

    return Container(
      padding: EdgeInsets.all(24.w),
      constraints: BoxConstraints(
        minHeight: 420.h, // ⬅️ Increased base height to avoid overflow
      ),
      decoration: BoxDecoration(
        color: isDarkMode ? colors.surface : colors.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          if (!isDarkMode)
            BoxShadow(
              color: Colors.black.withAlpha(20),
              blurRadius: 15,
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
      // ⬇️ Make sure content scrolls if it overflows
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  l10n.productImages,
                  style: AppTextStyles.h5.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: isDisabled
                          ? null
                          : () {
                        setState(() {
                          _isDirectImageUrl = !_isDirectImageUrl;
                        });
                      },
                      icon: Icon(
                        _isDirectImageUrl ? Icons.upload : Icons.link,
                        size: 18.sp,
                        color: colors.primary,
                      ),
                      label: Text(
                        _isDirectImageUrl ? l10n.uploadImage : l10n.addUrlOption,
                        style: AppTextStyles.buttonMedium.copyWith(
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // URL input mode
            if (_isDirectImageUrl) ...[
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _imageUrlController,
                      decoration: InputDecoration(
                        labelText: l10n.imageURL,
                        hintText: l10n.enterImageURLHint,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        filled: true,
                        fillColor: isDarkMode
                            ? colors.surface.withAlpha(128)
                            : Colors.grey.shade50,
                        prefixIcon: Icon(
                          Icons.link,
                          size: 20.sp,
                          color: colors.textSecondary,
                        ),
                        enabled: !isDisabled,
                        labelStyle: TextStyle(color: colors.textSecondary),
                        hintStyle: TextStyle(
                          color: colors.textSecondary.withAlpha(179),
                        ),
                      ),
                      style: TextStyle(color: colors.textPrimary),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  ElevatedButton(
                    onPressed: isDisabled ? null : _addImageUrl,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colors.primary,
                      foregroundColor: Colors.white,
                      padding:
                      EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                    child: Text(
                      l10n.add,
                      style: AppTextStyles.button.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
            ] else ...[
              // Upload zone
              DropTarget(
                onDragDone:
                isDisabled ? null : (details) => _handleDroppedFile(details.files),
                onDragEntered: (_) => setState(() => _isDragging = true),
                onDragExited: (_) => setState(() => _isDragging = false),
                child: GestureDetector(
                  onTap: isDisabled ? null : _pickImage,
                  child: DottedBorder(
                    options: RoundedRectDottedBorderOptions(
                      radius: Radius.circular(16.r),
                      color: _isDragging
                          ? colors.primary
                          : colors.primary.withAlpha(128),
                      strokeWidth: 2,
                      dashPattern: [6, 3],
                      borderPadding: EdgeInsets.zero,
                    ),
                    child: Container(
                      width: double.infinity,
                      height: 250.h, // ⬅️ Increased drop area height
                      decoration: BoxDecoration(
                        color: _isDragging
                            ? colors.primary.withAlpha(13)
                            : colors.surface.withAlpha(128),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: _buildImageContent(context),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14.sp,
                    color: colors.textSecondary,
                  ),
                  SizedBox(width: 6.w),
                  Text(
                    l10n.dragDropImage,
                    style: AppTextStyles.caption.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
            ],

            // Image gallery
            if (_images.isNotEmpty) ...[
              Text(
                l10n.uploadedImagesCount(_images.length),
                style: AppTextStyles.labelLarge.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              SizedBox(
                height: 140.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _images.length,
                  separatorBuilder: (context, index) => SizedBox(width: 12.w),
                  itemBuilder: (context, index) {
                    final image = _images[index];
                    return Stack(
                      children: [
                        Container(
                          width: 120.w,
                          height: 120.h,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: image.isPrimary
                                  ? colors.primary
                                  : colors.textPrimary.withAlpha(51),
                              width: image.isPrimary ? 2 : 1,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(11.r),
                            child: Image.network(
                              image.imageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Icon(Icons.image_not_supported,
                                      color: Colors.grey, size: 32.sp),
                            ),
                          ),
                        ),
                        if (image.isPrimary)
                          Positioned(
                            bottom: 8.h,
                            left: 8.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8.w, vertical: 4.h),
                              decoration: BoxDecoration(
                                color: colors.primary,
                                borderRadius: BorderRadius.circular(8.r),
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.primary.withAlpha(76),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                l10n.primaryImage,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        Positioned(
                          top: 8.h,
                          right: 8.w,
                          child: GestureDetector(
                            onTap: isDisabled
                                ? null
                                : () {
                              setState(() {
                                _images.removeAt(index);
                                if (image.isPrimary && _images.isNotEmpty) {
                                  _images[0] = ProductImageEntity(
                                    id: _images[0].id,
                                    productId: _images[0].productId,
                                    imageUrl: _images[0].imageUrl,
                                    isPrimary: true,
                                  );
                                }
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(6.w),
                              decoration: BoxDecoration(
                                color: colors.error,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.error.withAlpha(76),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 16.sp,
                              ),
                            ),
                          ),
                        ),
                        if (!image.isPrimary)
                          Positioned(
                            bottom: 8.h,
                            left: 8.w,
                            child: GestureDetector(
                              onTap: isDisabled
                                  ? null
                                  : () {
                                setState(() {
                                  _images = _images
                                      .map(
                                        (img) => ProductImageEntity(
                                      id: img.id,
                                      productId: img.productId,
                                      imageUrl: img.imageUrl,
                                      isPrimary: false,
                                    ),
                                  )
                                      .toList();

                                  _images[index] = ProductImageEntity(
                                    id: image.id,
                                    productId: image.productId,
                                    imageUrl: image.imageUrl,
                                    isPrimary: true,
                                  );
                                });
                              },
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8.w, vertical: 4.h),
                                decoration: BoxDecoration(
                                  color: Colors.black.withAlpha(153),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Text(
                                  l10n.setPrimary,
                                  style: AppTextStyles.labelSmall.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }


  Widget _buildVariantsSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.productVariants,
                style: AppTextStyles.h5.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              ElevatedButton.icon(
                onPressed: isDisabled ? null : _addVariant,
                icon: Icon(Icons.add, size: 18.sp),
                label: Text(
                  l10n.addVariant,
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            l10n.variantsDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 24.h),

          if (_variants.isEmpty)
            Container(
              padding: EdgeInsets.symmetric(vertical: 40.h, horizontal: 20.w),
              decoration: BoxDecoration(
                color: colors.textPrimary.withAlpha(13), // Alpha 0.05
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: colors.textPrimary.withAlpha(25), // Alpha 0.1
                  width: 1,
                ),
              ),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.tune,
                      size: 48.sp,
                      color: colors.textPrimary.withAlpha(76), // Alpha 0.3
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      l10n.noVariantsYet,
                      style: AppTextStyles.h6.copyWith(
                        color: colors.textPrimary.withAlpha(128), // Alpha 0.5
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      l10n.variantsHelp,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: colors.textPrimary.withAlpha(102), // Alpha 0.4
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: _variants.length,
              separatorBuilder: (context, index) => SizedBox(height: 16.h),
              itemBuilder: (context, index) =>
                  _buildVariantItem(context, index, l10n),
            ),
        ],
      ),
    );
  }

  Widget _buildVariantItem(BuildContext context, int index, AppLocalizations l10n) {
    final variant = _variants[index];
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = _isImageUploading || widget.isSubmitting;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.textPrimary.withAlpha(13), // Alpha 0.05
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.primary.withAlpha(51), width: 1), // Alpha 0.2
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and remove button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.variantNumbered(index + 1),
                style: AppTextStyles.h6.copyWith(
                  color: colors.textPrimary,
                ),
              ),
              IconButton(
                onPressed: isDisabled ? null : () => _removeVariant(index),
                icon: Icon(
                  Icons.delete_outline,
                  color: colors.error,
                  size: 20.sp,
                ),
                padding: EdgeInsets.zero,
                constraints: BoxConstraints(),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Size and Color row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: variant.size ?? '',
                  decoration: InputDecoration(
                    labelText: l10n.size,
                    hintText: l10n.sizeHint,
                    filled: true,
                    fillColor: isDarkMode
                        ? colors.surface.withAlpha(128) // Alpha 0.5
                        : Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    prefixIcon: Icon(Icons.straighten, size: 18.sp),
                    enabled: !isDisabled,
                    // Fix dark mode text
                    labelStyle: TextStyle(color: colors.textSecondary),
                    hintStyle: TextStyle(color: colors.textSecondary.withAlpha(179)), // Alpha 0.7
                  ),
                  style: TextStyle(color: colors.textPrimary),
                  onChanged: (value) => _updateVariant(index, size: value),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: TextFormField(
                  initialValue: variant.color ?? '',
                  decoration: InputDecoration(
                    labelText: l10n.color,
                    hintText: l10n.colorHint,
                    filled: true,
                    fillColor: isDarkMode
                        ? colors.surface.withAlpha(128) // Alpha 0.5
                        : Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    prefixIcon: Icon(Icons.palette, size: 18.sp),
                    enabled: !isDisabled,
                    // Fix dark mode text
                    labelStyle: TextStyle(color: colors.textSecondary),
                    hintStyle: TextStyle(color: colors.textSecondary.withAlpha(179)), // Alpha 0.7
                  ),
                  style: TextStyle(color: colors.textPrimary),
                  onChanged: (value) => _updateVariant(index, color: value),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Price adjustment and stock row
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: variant.priceAdjustment.toString(),
                  decoration: InputDecoration(
                    labelText: l10n.priceAdjustment,
                    hintText: l10n.priceAdjustmentHint,
                    filled: true,
                    fillColor: isDarkMode
                        ? colors.surface.withAlpha(128) // Alpha 0.5
                        : Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    prefixIcon: Icon(Icons.attach_money, size: 18.sp),
                    enabled: !isDisabled,
                    // Fix dark mode text
                    labelStyle: TextStyle(color: colors.textSecondary),
                    hintStyle: TextStyle(color: colors.textSecondary.withAlpha(179)), // Alpha 0.7
                  ),
                  style: TextStyle(color: colors.textPrimary),
                  keyboardType: TextInputType.numberWithOptions(
                    decimal: true,
                    signed: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^-?\d*\.?\d{0,2}'),
                    ),
                  ],
                  onChanged: (value) {
                    final priceAdj = double.tryParse(value) ?? 0.0;
                    _updateVariant(index, priceAdjustment: priceAdj);
                  },
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: TextFormField(
                  initialValue: variant.stockQuantity.toString(),
                  decoration: InputDecoration(
                    labelText: l10n.stockQuantity,
                    hintText: l10n.enterStock,
                    filled: true,
                    fillColor: isDarkMode
                        ? colors.surface.withAlpha(128) // Alpha 0.5
                        : Colors.grey.shade50,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
                    prefixIcon: Icon(Icons.inventory, size: 18.sp),
                    enabled: !isDisabled,
                    // Fix dark mode text
                    labelStyle: TextStyle(color: colors.textSecondary),
                    hintStyle: TextStyle(color: colors.textSecondary.withAlpha(179)), // Alpha 0.7
                  ),
                  style: TextStyle(color: colors.textPrimary),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (value) {
                    final stock = int.tryParse(value) ?? 0;
                    _updateVariant(index, stockQuantity: stock);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImageContent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isImageUploading) {
      return _buildUploadingIndicator(context, l10n);
    } else if (_imageFile != null) {
      return Image.file(_imageFile!, fit: BoxFit.cover);
    } else {
      return _buildImagePlaceholder(context, l10n);
    }
  }

  Widget _buildUploadingIndicator(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withAlpha(76), // Alpha 0.3
            colors.primary.withAlpha(25), // Alpha 0.1
          ],
        ),
      ),
      child: Center(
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
      ),
    );
  }

  Widget _buildImagePlaceholder(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDisabled = widget.isSubmitting;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.primary.withAlpha(51), // Alpha 0.2
            colors.primary.withAlpha(13), // Alpha 0.05
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_rounded,
              size: 50.sp,
              color: isDisabled
                  ? colors.primary.withAlpha(128) // Alpha 0.5
                  : colors.primary,
            ),
            SizedBox(height: 12.h),
            Text(
              l10n.tapToUploadImage,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyLarge.copyWith(
                color: isDisabled
                    ? colors.primary.withAlpha(128) // Alpha 0.5
                    : colors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              l10n.orUploadFrom,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              onPressed: isDisabled ? null : _pickImage,
              icon: Icon(Icons.upload_file_rounded, size: 18.sp),
              label: Text(
                l10n.browse,
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    bool isDisabled = false,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
  }) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.labelLarge.copyWith(
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          enabled: !isDisabled,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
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
              color: isDisabled
                  ? colors.textSecondary.withAlpha(128) // Alpha 0.5
                  : colors.textSecondary,
            ),
            contentPadding: EdgeInsets.symmetric(
              vertical: 16.h,
              horizontal: 16.w,
            ),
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

  Widget _buildCheckboxTile({
    required String title,
    required String subtitle,
    required bool value,
    required void Function(bool?)? onChanged,
  }) {
    final colors = context.colors;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: colors.textPrimary.withAlpha(13), // Alpha 0.05
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: value
              ? colors.primary.withAlpha(76) // Alpha 0.3
              : colors.textPrimary.withAlpha(25), // Alpha 0.1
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
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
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

  Widget _buildActionButtons(BuildContext context, AppLocalizations l10n) {
    final colors = context.colors;
    final isDisabled =
        _isImageUploading || widget.isSubmitting || !_categoriesLoaded;

    return Row(
      children: [
        // Cancel Button
        Expanded(
          child: SizedBox(
            height: 56.h,
            child: OutlinedButton(
              onPressed: widget.onCancel,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: colors.textSecondary.withAlpha(153), // Alpha 0.6
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                foregroundColor: colors.textSecondary,
              ),
              child: Text(
                l10n.cancel,
                style: AppTextStyles.button.copyWith(
                  color: colors.textSecondary,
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
                disabledBackgroundColor: colors.primary.withAlpha(76), // Alpha 0.3
                disabledForegroundColor: Colors.white.withAlpha(128), // Alpha 0.5
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 3,
              ),
              child: Text(
                widget.isEdit ? l10n.updateProduct : l10n.createProduct,
                style: AppTextStyles.button.copyWith(color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }
}