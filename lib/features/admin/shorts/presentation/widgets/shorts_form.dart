import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:uuid/uuid.dart';
import 'package:media_kit/media_kit.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/utils/dashed_border_painter.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../domain/entities/shorts_entity.dart';
import '../../../shared/presentation/cubit/image_upload_cubit.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';
import '../../../shared/presentation/widgets/image_picker_widget.dart';
import '../../../shared/presentation/widgets/video_picker_widget.dart';
import '../widgets/shorts_video_player.dart';
import '../cubit/video_player_cubit.dart';

class ShortForm extends StatefulWidget {
  final ShortEntity? short;
  final bool isEdit;
  final Function(ShortEntity) onSubmit;
  final VoidCallback onCancel;
  final bool isSubmitting;

  const ShortForm({
    Key? key,
    this.short,
    this.isEdit = false,
    required this.onSubmit,
    required this.onCancel,
    this.isSubmitting = false,
  }) : super(key: key);

  @override
  State<ShortForm> createState() => _ShortFormState();
}

class _ShortFormState extends State<ShortForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleEnController = TextEditingController();
  final _titleNpController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _descriptionNpController = TextEditingController();

  String _videoUrl = '';
  String _thumbnailUrl = '';
  String _selectedProductId = '';
  bool _isLoading = false;
  bool _isUploadingVideo = false;
  bool _isUploadingThumbnail = false;
  List<ProductEntity> _products = [];
  bool _isVideoInitialized = false;
  bool _isVideoPlaying = false;
  bool _isError = false;
  String _errorMessage = '';

  late VideoPlayerCubit _videoPlayerCubit;

  @override
  void initState() {
    super.initState();
    // Initialize MediaKit (Make sure you've called MediaKit.ensureInitialized() in your main.dart)
    _videoPlayerCubit = VideoPlayerCubit();
    _loadProductsFromAdmin();
    _initializeFormData();
  }

  void _loadProductsFromAdmin() {
    final adminDataState = context.read<AdminDataBloc>().state;
    if (adminDataState.products.isNotEmpty) {
      setState(() {
        _products = adminDataState.products;
        if (_selectedProductId.isEmpty && _products.isNotEmpty) {
          _selectedProductId = _products.first.id;
        }
      });
      
    } else {
      // If for some reason products aren't loaded yet, request them
      
      context.read<AdminDataBloc>().add(RefreshProductsDataEvent());
    }
  }

  void _initializeFormData() {
    if (widget.short != null) {
      _titleEnController.text = widget.short!.titleEn;
      _titleNpController.text = widget.short!.titleNp;
      _descriptionEnController.text = widget.short!.descriptionEn;
      _descriptionNpController.text = widget.short!.descriptionNp;
      _videoUrl = widget.short!.videoUrl;
      _thumbnailUrl = widget.short!.thumbnailUrl;
      _selectedProductId = widget.short!.productId;
      _initializeVideoPlayer();
    }
  }

  void _initializeVideoPlayer() {
    if (_videoUrl.isNotEmpty) {
      setState(() {
        _isError = false;
        _errorMessage = '';
      });

      try {
        
        _videoPlayerCubit.initialize(_videoUrl);
      } catch (e) {
        
        setState(() {
          _isError = true;
          _errorMessage = 'Error creating video player: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _titleEnController.dispose();
    _titleNpController.dispose();
    _descriptionEnController.dispose();
    _descriptionNpController.dispose();
    _videoPlayerCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = _isUploadingVideo || _isUploadingThumbnail || widget.isSubmitting;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _videoPlayerCubit),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<AdminDataBloc, AdminDataState>(
            listener: (context, state) {
              if (state.products.isNotEmpty) {
                setState(() {
                  _products = state.products;
                  if (_selectedProductId.isEmpty && _products.isNotEmpty) {
                    _selectedProductId = _products.first.id;
                  }
                });
                
              }
            },
          ),
          BlocListener<ImageUploadCubit, ImageUploadState>(
            listener: (context, state) {
              if (state is ImageUploadLoading) {
                setState(() {
                  _isUploadingThumbnail = true;
                });
              } else if (state is ImageUploadSuccess) {
                setState(() {
                  _thumbnailUrl = state.imageUrl;
                  _isUploadingThumbnail = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Thumbnail uploaded successfully'),
                    backgroundColor: colors.success,
                    behavior: SnackBarBehavior.floating,
                    margin: EdgeInsets.all(16.r),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  ),
                );
              } else if (state is ImageUploadError) {
                setState(() {
                  _isUploadingThumbnail = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Failed to upload thumbnail: ${state.message}'),
                    backgroundColor: colors.error,
                    behavior: SnackBarBehavior.floating,
                    margin: EdgeInsets.all(16.r),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
                  ),
                );
              }
            },
          ),
          BlocListener<VideoPlayerCubit, VideoPlayerState>(
            listener: (context, state) {
              if (state is VideoPlayerReady) {
                setState(() {
                  _isVideoInitialized = true;
                  _isVideoPlaying = state.isPlaying;
                });
              } else if (state is VideoPlayerError) {
                setState(() {
                  _isError = true;
                  _errorMessage = state.message;
                  _isVideoInitialized = false;
                });
              }
            },
          ),
        ],
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildBasicInfoSection(isDarkMode, isDisabled),
              SizedBox(height: 32.h),
              _buildVideoSection(isDarkMode, isDisabled),
              SizedBox(height: 32.h),
              _buildThumbnailSection(isDarkMode, isDisabled),
              SizedBox(height: 32.h),
              _buildProductLinkSection(isDarkMode, isDisabled),
              SizedBox(height: 32.h),
              _buildActionButtons(isDisabled),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBasicInfoSection(bool isDarkMode, bool isDisabled) {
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
            'Basic Information',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 20.h),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  controller: _titleEnController,
                  label: 'Title (English)',
                  hintText: 'Enter short title in English',
                  icon: Icons.title,
                  isDisabled: isDisabled,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter short title in English';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _buildTextField(
                  controller: _titleNpController,
                  label: 'Title (Nepali)',
                  hintText: 'Enter short title in Nepali',
                  icon: Icons.language,
                  isDisabled: isDisabled,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter short title in Nepali';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          _buildTextField(
            controller: _descriptionEnController,
            label: 'Description (English)',
            hintText: 'Enter short description in English',
            icon: Icons.description,
            isDisabled: isDisabled,
            maxLines: 3,
          ),
          SizedBox(height: 20.h),
          _buildTextField(
            controller: _descriptionNpController,
            label: 'Description (Nepali)',
            hintText: 'Enter short description in Nepali',
            icon: Icons.description,
            isDisabled: isDisabled,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoSection(bool isDarkMode, bool isDisabled) {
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
            'Video Content',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Upload a short video for your product. Recommended aspect ratio is 9:16 (vertical) with max length of 60 seconds.',
            style: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 20.h),
          VideoPickerWidget(
            onPickVideo: (file) {
              setState(() {
                _isUploadingVideo = true;
              });
              // Simulate video upload - in a real app, replace this with actual upload
              Future.delayed(const Duration(seconds: 2), () {
                setState(() {
                  // For testing, use a known working video URL
                  _videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
                  _isUploadingVideo = false;
                  _isError = false;
                  _errorMessage = '';

                  // Reinitialize the video player with the new URL
                  _videoPlayerCubit.dispose();
                  _initializeVideoPlayer();
                });
              });
            },
          ),
          SizedBox(height: 20.h),
          BlocBuilder<VideoPlayerCubit, VideoPlayerState>(
            builder: (context, state) {
              if (state is VideoPlayerReady && _videoUrl.isNotEmpty) {
                return SizedBox(
                  height: 300.h,
                  child: ShortsVideoPlayer(
                    videoUrl: _videoUrl,
                    thumbnailUrl: _thumbnailUrl,
                    borderRadius: BorderRadius.circular(12.r),
                    onClose: () {
                      setState(() {
                        _videoUrl = '';
                        _videoPlayerCubit.dispose();
                        _isVideoInitialized = false;
                        _isVideoPlaying = false;
                      });
                    },
                  ),
                );
              } else if (state is VideoPlayerLoading) {
                return _buildVideoLoading(isDarkMode);
              } else if (state is VideoPlayerError || _isError) {
                return _buildVideoError(isDarkMode);
              } else if (_isUploadingVideo) {
                return _buildVideoUploading(isDarkMode);
              } else {
                return _buildVideoPlaceholder(isDarkMode);
              }
            },
          ),
          SizedBox(height: 20.h),
          _buildTextField(
            initialValue: _videoUrl,
            label: 'Video URL',
            hintText: 'Enter video URL if not uploading directly',
            icon: Icons.link,
            isDisabled: isDisabled,
            onChanged: (value) {
              setState(() {
                if (value != _videoUrl) {
                  _videoUrl = value;
                  _videoPlayerCubit.dispose();
                  _isVideoInitialized = false;
                  _isError = false;
                  _errorMessage = '';

                  if (value.isNotEmpty) {
                    _initializeVideoPlayer();
                  }
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailSection(bool isDarkMode, bool isDisabled) {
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
            'Thumbnail',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Upload a thumbnail image for your short video. This will be displayed in the shorts feed.',
            style: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 20.h),
          ImagePickerWidget(
            onPickImage: (file) {
              context.read<ImageUploadCubit>().uploadImage(file, folder: 'shorts');
            },
          ),
          SizedBox(height: 20.h),
          if (_thumbnailUrl.isNotEmpty)
            _buildThumbnailPreview(isDarkMode)
          else if (_isUploadingThumbnail)
            _buildThumbnailUploading(isDarkMode)
          else
            _buildThumbnailPlaceholder(isDarkMode),
          SizedBox(height: 20.h),
          _buildTextField(
            initialValue: _thumbnailUrl,
            label: 'Thumbnail URL',
            hintText: 'Enter thumbnail URL if not uploading directly',
            icon: Icons.link,
            isDisabled: isDisabled,
            onChanged: (value) {
              setState(() {
                _thumbnailUrl = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProductLinkSection(bool isDarkMode, bool isDisabled) {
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
            'Product Link',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'Select a product to link with this short video for better engagement and sales.',
            style: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
          ),
          SizedBox(height: 20.h),
          if (_products.isEmpty)
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  CircularProgressIndicator(strokeWidth: 2, color: colors.primary),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Text(
                      'Loading products from AdminDataBloc...',
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            )
          else
            _buildDropdownField(
              value: _selectedProductId.isNotEmpty &&
                  _products.any((p) => p.id == _selectedProductId)
                  ? _selectedProductId
                  : _products.isNotEmpty
                  ? _products.first.id
                  : null,
              labelText: 'Select Product',
              isDarkMode: isDarkMode,
              items: _products.map((product) {
                return DropdownMenuItem<String>(
                  value: product.id,
                  child: Text(
                    '${product.nameEn} (Rs. ${product.price.toStringAsFixed(0)})',
                  ),
                );
              }).toList(),
              onChanged: isDisabled ? null : (value) {
                if (value != null) {
                  setState(() {
                    _selectedProductId = value;
                  });
                }
              },
            ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    TextEditingController? controller,
    String? initialValue,
    required String label,
    required String hintText,
    required IconData icon,
    bool isDisabled = false,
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
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        TextFormField(
          controller: controller,
          initialValue: controller == null ? initialValue : null, // Cannot have both controller and initialValue
          enabled: !isDisabled,
          validator: validator,
          maxLines: maxLines,
          style: TextStyle(
            fontSize: 15.sp,
            color: colors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: isDarkMode
                ? colors.surface.withOpacity(0.5)
                : Colors.grey.shade50,
            hintText: hintText,
            hintStyle: TextStyle(
              fontSize: 14.sp,
              color: colors.textSecondary,
            ),
            prefixIcon: Icon(
              icon,
              size: 20.sp,
              color: isDisabled ? colors.textSecondary.withOpacity(0.5) : colors.textSecondary,
            ),
            contentPadding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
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
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String? value,
    required String labelText,
    required bool isDarkMode,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?)? onChanged,
  }) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
        SizedBox(height: 8.h),
        Container(
          decoration: BoxDecoration(
            color: isDarkMode
                ? colors.surface.withOpacity(0.5)
                : Colors.grey.shade50,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: colors.textPrimary.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              prefixIcon: Icon(
                Icons.shopping_bag,
                size: 20.sp,
                color: colors.textSecondary,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12.r),
                borderSide: BorderSide.none,
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: 16.h,
              ),
            ),
            style: TextStyle(
              fontSize: 15.sp,
              color: colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
            dropdownColor: isDarkMode ? colors.surface : Colors.white,
            items: items,
            onChanged: onChanged,
            isExpanded: true,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(bool isDisabled) {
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
                  color: isDisabled ? colors.textSecondary.withOpacity(0.3) : colors.textSecondary,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: isDisabled ? colors.textSecondary.withOpacity(0.3) : colors.textSecondary,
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
                widget.isEdit ? 'Update Short' : 'Create Short',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoLoading(bool isDarkMode) {
    final colors = context.colors;

    return Container(
      height: 300.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3.w,
              color: colors.primary,
            ),
            SizedBox(height: 16.h),
            Text(
              'Loading video...',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoError(bool isDarkMode) {
    final colors = context.colors;

    return Container(
      height: 300.h,
      decoration: BoxDecoration(
        color: colors.error.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.error.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 48.sp,
              color: colors.error,
            ),
            SizedBox(height: 16.h),
            Text(
              'Failed to load video',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: colors.error,
              ),
            ),
            SizedBox(height: 8.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Text(
                _errorMessage,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isError = false;
                  _errorMessage = '';
                  _initializeVideoPlayer();
                });
              },
              icon: Icon(Icons.refresh, size: 18.sp),
              label: Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: Colors.white,
              ),
            ),
            SizedBox(height: 8.h),
            TextButton(
              onPressed: () {
                setState(() {
                  // For testing, use a known working video
                  _videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
                  _isError = false;
                  _errorMessage = '';
                  _videoPlayerCubit.dispose();
                  _initializeVideoPlayer();
                });
              },
              child: Text(
                'Use Test Video',
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoUploading(bool isDarkMode) {
    final colors = context.colors;

    return Container(
      height: 300.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3.w,
              color: colors.primary,
            ),
            SizedBox(height: 16.h),
            Text(
              'Uploading video...',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Please wait while your video is being processed',
              style: TextStyle(
                fontSize: 14.sp,
                color: colors.textSecondary.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlaceholder(bool isDarkMode) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(12.r);

    return Container(
      height: 300.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: borderRadius,
      ),
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: colors.primary.withOpacity(0.3),
          strokeWidth: 1.0,
          gap: 5.0,
          borderRadius: borderRadius,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_library_rounded,
                size: 64.sp,
                color: colors.primary.withOpacity(0.6),
              ),
              SizedBox(height: 16.h),
              Text(
                'No video selected',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.primary.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Click above to upload a video',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 16.h),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    // For testing, use a known working video
                    _videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
                    _initializeVideoPlayer();
                  });
                },
                icon: Icon(
                  Icons.play_circle_fill,
                  size: 16.sp,
                  color: colors.primary,
                ),
                label: Text(
                  'Use Test Video',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailPreview(bool isDarkMode) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: Image.network(
              _thumbnailUrl,
              width: double.infinity,
              height: 200.h,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: double.infinity,
                height: 200.h,
                color: Colors.grey[200],
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 40.sp,
                        color: Colors.grey[400],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Failed to load image',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 8.h,
            right: 8.w,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 20.sp,
                ),
                onPressed: () {
                  setState(() {
                    _thumbnailUrl = '';
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThumbnailUploading(bool isDarkMode) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: colors.primary.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3.w,
              color: colors.primary,
            ),
            SizedBox(height: 16.h),
            Text(
              'Uploading thumbnail...',
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: colors.textSecondary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'Please wait while your image is being processed',
              style: TextStyle(
                fontSize: 14.sp,
                color: colors.textSecondary.withOpacity(0.8),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailPlaceholder(bool isDarkMode) {
    final colors = context.colors;
    final borderRadius = BorderRadius.circular(12.r);

    return Container(
      width: double.infinity,
      height: 200.h,
      decoration: BoxDecoration(
        color: colors.textPrimary.withOpacity(0.05),
        borderRadius: borderRadius,
      ),
      child: CustomPaint(
        painter: DashedBorderPainter(
          color: colors.primary.withOpacity(0.3),
          strokeWidth: 1.0,
          gap: 5.0,
          borderRadius: borderRadius,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.image_rounded,
                size: 48.sp,
                color: colors.primary.withOpacity(0.6),
              ),
              SizedBox(height: 12.h),
              Text(
                'No thumbnail selected',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: colors.primary.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                'Click above to upload a thumbnail',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: colors.textSecondary,
                ),
              ),
              SizedBox(height: 12.h),
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    // Use a test thumbnail URL
                    _thumbnailUrl = 'https://picsum.photos/800/1400';
                  });
                },
                icon: Icon(
                  Icons.photo_library,
                  size: 16.sp,
                  color: colors.primary,
                ),
                label: Text(
                  'Use Test Thumbnail',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 14.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      if (_videoUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please upload a video or provide a video URL'),
            backgroundColor: context.colors.error,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
        );
        return;
      }

      if (_thumbnailUrl.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Please upload a thumbnail or provide a thumbnail URL'),
            backgroundColor: context.colors.error,
            behavior: SnackBarBehavior.floating,
            margin: EdgeInsets.all(16.r),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
          ),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      final short = ShortEntity(
        id: widget.short?.id ?? const Uuid().v4(),
        titleEn: _titleEnController.text.trim(),
        titleNp: _titleNpController.text.trim(),
        descriptionEn: _descriptionEnController.text.trim(),
        descriptionNp: _descriptionNpController.text.trim(),
        videoUrl: _videoUrl,
        thumbnailUrl: _thumbnailUrl,
        productId: _selectedProductId,
        viewCount: widget.short?.viewCount ?? 0,
        likeCount: widget.short?.likeCount ?? 0,
      );

      widget.onSubmit(short);
    }
  }
}