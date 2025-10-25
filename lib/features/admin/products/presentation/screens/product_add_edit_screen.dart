import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/resources/app_text_styles.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';

import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_form.dart';
import '../widgets/product_form_shimmer.dart';

/// Screen for adding and editing products in the admin panel.
///
/// This screen handles both creation of new products and editing of existing ones.
/// It manages loading states, handles form submission, and provides feedback
/// for success or error conditions.
class ProductAddEditScreen extends StatefulWidget {
  /// ID of the product to edit (null for adding a new product)
  final String? id;

  const ProductAddEditScreen({super.key, this.id});

  @override
  State<ProductAddEditScreen> createState() => _ProductAddEditScreenState();
}

class _ProductAddEditScreenState extends State<ProductAddEditScreen> with TickerProviderStateMixin {
  /// The product being edited (null when creating a new product)
  ProductEntity? _product;

  /// Flag to indicate if the product data is still loading
  bool _isLoading = false;

  /// Flag to show saving overlay during create/update operations
  bool _isSavingProduct = false;

  /// Animation controllers for entrance animations
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;

  @override
  void initState() {
    super.initState();

    // Initialize entrance animations
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.6, curve: Curves.easeOut)),
    );

    _slideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.0, 0.8, curve: Curves.easeOutCubic)),
    );

    _animationController.forward();

    // Try to get product from cache first when editing an existing product
    if (widget.id != null && widget.id!.isNotEmpty) {
      final admin = context.read<AdminDataBloc>().state;

      try {
        // Try to find the product in the AdminDataBloc cache
        final product = admin.products.firstWhere(
              (p) => p.id == widget.id,
        );

        _product = product;
        
      } catch (_) {
        // If not in cache, fetch from API
        _isLoading = true;
        
        context.read<ProductBloc>().add(GetProductEvent(id: widget.id!));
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
    final isEdit = widget.id != null && widget.id!.isNotEmpty;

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
                  child: BlocConsumer<ProductBloc, ProductState>(
                    listener: (context, state) {
                      if (state is ProductLoaded) {
                        setState(() {
                          _product = state.product;
                          _isLoading = false;
                        });
                      } else if (state is ProductLoading) {
                        if (state.operation == ProductOperation.create ||
                            state.operation == ProductOperation.update) {
                          setState(() {
                            _isSavingProduct = true;
                          });
                        }
                      } else if (state is ProductOperationSuccess) {
                        setState(() {
                          _isSavingProduct = false;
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

                        // Refresh global state and navigate back
                        context.read<AdminDataBloc>().add(RefreshProductsDataEvent());
                        context.go('/admin/products');
                      } else if (state is ProductError) {
                        setState(() {
                          _isLoading = false;
                          _isSavingProduct = false;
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
                            _buildHeader(context, l10n, isEdit),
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

        // Full-screen overlay for saving operations
        if (_isSavingProduct) _buildSavingOverlay(context, l10n, isEdit),
      ],
    );
  }

  /// Builds a fullscreen overlay shown during product saving operations
  Widget _buildSavingOverlay(BuildContext context, AppLocalizations l10n, bool isEdit) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: Colors.black.withAlpha(128), // Alpha 0.5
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
                color: Colors.black.withAlpha(51), // Alpha 0.2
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
                isEdit ? l10n.updatingProduct : l10n.creatingProduct,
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

  /// Builds the header section with title and back button
  Widget _buildHeader(BuildContext context, AppLocalizations l10n, bool isEdit) {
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
              color: Colors.black.withAlpha(20), // Alpha 0.08
              blurRadius: 15,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? l10n.editProduct : l10n.addProduct,
                  style: AppTextStyles.h2.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  isEdit ? l10n.updateProductDesc : l10n.createProductDesc,
                  style: AppTextStyles.bodyLarge.copyWith(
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
                  color: colors.primary.withAlpha(76), // Alpha 0.3
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: InkWell(
              onTap: () => context.go('/admin/products'),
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
                    l10n.back,
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: Colors.white,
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

  /// Builds the main form content or loading shimmer
  Widget _buildFormContent(
      BuildContext context,
      ProductState state,
      AppLocalizations l10n,
      bool isEdit,
      ) {
    // Show shimmer loading effect while product data is loading
    if (_isLoading || (state is ProductLoading && _product == null)) {
      return const ProductFormShimmer();
    }

    // Show the product form once data is available
    return ProductForm(
      product: _product,
      isEdit: isEdit,
      isSubmitting: _isSavingProduct,
      onSubmit: (updated) {
        if (isEdit) {
          // For editing, make sure to preserve the ID
          final withId = updated.copyWith(id: widget.id);
          context.read<ProductBloc>().add(UpdateProductEvent(product: withId));
        } else {
          // For creating new products
          context.read<ProductBloc>().add(AddProductEvent(product: updated));
        }
      },
      onCancel: () => context.go('/admin/products'),
    );
  }
}